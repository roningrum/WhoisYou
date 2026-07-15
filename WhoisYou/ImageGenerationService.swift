//
//  ImageGenerationService.swift
//  WhoisYou
//
//  Calls Bytedance Seedream image-to-image API to blend user face with an artist's style.
//

import UIKit
import Foundation

enum ImageGenerationError: LocalizedError {
    case imageEncodingFailed
    case missingAPIKey
    case apiError(Int, String)
    case invalidResponse
    case downloadFailed

    var errorDescription: String? {
        switch self {
        case .imageEncodingFailed:        return "Failed to encode face image."
        case .missingAPIKey:              return "API key is not configured."
        case .apiError(let code, let m):  return "API error \(code): \(m)"
        case .invalidResponse:            return "Unexpected response from server."
        case .downloadFailed:             return "Could not download the generated image."
        }
    }
}

final class ImageGenerationService {

    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest  = 120
        config.timeoutIntervalForResource = 180
        session = URLSession(configuration: config)
    }

    func generate(userFace: UIImage, artistName: String) async throws -> UIImage {
        guard !APIConfig.apiKey.isEmpty else { throw ImageGenerationError.missingAPIKey }

        // Downscale to max 1024px to keep base64 payload manageable
        let resized  = userFace.resized(maxDimension: 1024)
        guard let jpegData = resized.jpegData(compressionQuality: 0.85) else {
            throw ImageGenerationError.imageEncodingFailed
        }
        let dataURI = "data:image/jpeg;base64," + jpegData.base64EncodedString()

        var request = URLRequest(url: URL(string: "\(APIConfig.baseURL)/images/generations")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(APIConfig.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json",            forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model":           APIConfig.imageGenerationModel,
            "prompt":          APIConfig.generateMixPrompt(artistName: artistName),
            "image":           dataURI,
            "size":            APIConfig.imageGenerationSize,
            "watermark":       false,
            "response_format": "url"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            let msg = String(data: data, encoding: .utf8) ?? "No message"
            throw ImageGenerationError.apiError(http.statusCode, msg)
        }

        guard
            let json      = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let dataArray = json["data"] as? [[String: Any]],
            let first     = dataArray.first,
            let urlStr    = first["url"] as? String,
            let imageURL  = URL(string: urlStr)
        else {
            throw ImageGenerationError.invalidResponse
        }

        let (imgData, _) = try await session.data(from: imageURL)
        guard let image = UIImage(data: imgData) else {
            throw ImageGenerationError.downloadFailed
        }
        return image
    }
}

// MARK: - UIImage resize helper

private extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage {
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension else { return self }
        let scale = maxDimension / maxSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in draw(in: CGRect(origin: .zero, size: newSize)) }
    }
}
