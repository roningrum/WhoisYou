//
//  Constant.swift
//  WhoisYou
//

enum APIConfig {
    static let baseURL = "https://ark.ap-southeast.bytepluses.com/api/v3"
    static let apiKey  = "0189003b-22c1-4166-8989-b3727b7ae52e"
    static let imageGenerationModel = "seedream-4-0-250828"
    static let imageGenerationSize  = "2048x2048"

    static func generateMixPrompt(artistName: String) -> String {
        """
        Create a square photorealistic portrait based on the reference image. \
        Preserve the exact same person and natural facial identity from the source; \
        do not replace, morph, or copy another person's face. Give the person a \
        \(artistName)-inspired cinematic star vibe: adopt their iconic style, hair, \
        fashion, lighting, and aesthetic while keeping the subject's own face and \
        identity completely intact. This is for a "who do I resemble" app. \
        No text, no watermark.
        """
    }
}
