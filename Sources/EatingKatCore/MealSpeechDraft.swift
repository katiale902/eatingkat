import Foundation

public enum MealSpeechLanguage: String, CaseIterable, Sendable {
    case english = "en-US"
    case romanian = "ro-RO"
    case russian = "ru-RU"
}

/// Transient editable text, not a confirmed meal. No audio or network access.
public struct MealSpeechDraft: Equatable, Sendable {
    public let language: MealSpeechLanguage
    public let transcript: String
    public init?(language: MealSpeechLanguage, transcript: String) {
        let text = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.count <= 4000 else { return nil }
        self.language = language
        self.transcript = text
    }
}
