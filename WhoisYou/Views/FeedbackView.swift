//
//  FeedbackView.swift
//  WhoisYou
//

import SwiftUI

struct FeedbackView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var feedbackText = ""
    @State private var sentimentResult: SentimentResult? = nil
    @State private var submittedFeedbacks: [SubmittedFeedback] = []

    private let analyzer = SentimentAnalyzer()

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.16).ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        inputSection
                        if let result = sentimentResult {
                            sentimentIndicator(result)
                        }
                        if !submittedFeedbacks.isEmpty {
                            historySection
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 48)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: feedbackText) { _, newText in
            sentimentResult = newText.isEmpty ? nil : analyzer.analyze(text: newText)
        }
    }

    // MARK: - Header

    private var topHeader: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }

            Spacer()

            Text("Feedback")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Color.clear.frame(width: 38, height: 38)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    // MARK: - Input

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Share your experience")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            Text("How was your Raiyu match? Let us know.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.5))

            TextEditor(text: $feedbackText)
                .frame(minHeight: 110)
                .padding(12)
                .scrollContentBackground(.hidden)
                .background(Color.white.opacity(0.07))
                .foregroundColor(.white)
                .font(.system(size: 14))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )

            Button { submitFeedback() } label: {
                Text("Submit")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        feedbackText.isEmpty
                            ? AnyShapeStyle(Color.white.opacity(0.12))
                            : AnyShapeStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.5, green: 0.25, blue: 0.85),
                                             Color(red: 0.85, green: 0.35, blue: 0.65)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                              )
                    )
                    .clipShape(Capsule())
            }
            .disabled(feedbackText.isEmpty)
        }
        .padding(.top, 8)
    }

    // MARK: - Live Sentiment Indicator

    private func sentimentIndicator(_ result: SentimentResult) -> some View {
        HStack(spacing: 14) {
            Text(result.level.emoji)
                .font(.system(size: 38))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Sentiment:")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.55))
                    Text(result.level.label)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(result.level.color)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(result.level.color)
                            .frame(
                                width: geo.size.width * CGFloat((result.score + 1) / 2),
                                height: 6
                            )
                            .animation(.easeInOut(duration: 0.3), value: result.score)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - History

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Your Feedbacks")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            ForEach(submittedFeedbacks) { item in
                feedbackRow(item)
            }
        }
    }

    private func feedbackRow(_ feedback: SubmittedFeedback) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(feedback.sentiment.level.emoji)
                Text(feedback.sentiment.level.label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(feedback.sentiment.level.color)
                Spacer()
                Text(feedback.date.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.35))
            }
            Text(feedback.text)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.75))
                .lineLimit(3)
        }
        .padding(14)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Actions

    private func submitFeedback() {
        guard !feedbackText.isEmpty else { return }
        let result = analyzer.analyze(text: feedbackText)
        submittedFeedbacks.insert(
            SubmittedFeedback(text: feedbackText, sentiment: result),
            at: 0
        )
        feedbackText = ""
        sentimentResult = nil
    }
}

#Preview {
    FeedbackView()
}
