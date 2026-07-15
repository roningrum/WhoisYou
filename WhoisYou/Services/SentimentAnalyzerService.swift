//
//  SentimentAnalyzerService.swift
//  WhoisYou
//

import NaturalLanguage

final class SentimentAnalyzer {
    private let tagger = NLTagger(tagSchemes: [.sentimentScore])

    func analyze(text: String) -> SentimentResult {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return SentimentResult(score: 0, level: .neutral)
        }
        tagger.string = text
        let (tag, _) = tagger.tag(at: text.startIndex, unit: .paragraph, scheme: .sentimentScore)
        let score = Double(tag?.rawValue ?? "0") ?? 0.0
        return SentimentResult(score: score, level: sentimentLevel(for: score))
    }

    private func sentimentLevel(for score: Double) -> SentimentLevel {
        switch score {
        case 0.3...:    return .positive
        case ..<(-0.3): return .negative
        default:        return .neutral
        }
    }
}

enum SentimentLevel {
    case positive, neutral, negative

    var emoji: String {
        switch self {
        case .positive: return "😍"
        case .neutral:  return "😐"
        case .negative: return "😤"
        }
    }

    var label: String {
        switch self {
        case .positive: return "Positive"
        case .neutral:  return "Neutral"
        case .negative: return "Negative"
        }
    }

    var color: Color {
        switch self {
        case .positive: return Color(red: 0.2, green: 0.85, blue: 0.5)
        case .neutral:  return Color(red: 0.95, green: 0.65, blue: 0.1)
        case .negative: return Color(red: 0.95, green: 0.35, blue: 0.35)
        }
    }
}

struct SentimentResult {
    let score: Double
    let level: SentimentLevel
}

struct SubmittedFeedback: Identifiable {
    let id   = UUID()
    let text: String
    let sentiment: SentimentResult
    let date = Date()
}

// Color needs SwiftUI — import here for the color property
import SwiftUI
