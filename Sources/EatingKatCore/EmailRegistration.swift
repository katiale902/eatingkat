import Foundation

/// Local input validation only. Verification must be performed by the authentication provider.
public enum EmailRegistration {
    public static func normalizedEmail(_ input: String) -> String? {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value.utf8.count <= 254,
              !value.contains(where: { $0.isWhitespace || $0.isNewline || $0.isASCII && $0.asciiValue.map { $0 < 32 || $0 == 127 } == true })
        else { return nil }
        let parts = value.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, parts[0].utf8.count <= 64,
              parts[1].contains("."), !parts[1].hasPrefix("."), !parts[1].hasSuffix(".")
        else { return nil }
        return String(parts[0]) + "@" + parts[1].lowercased()
    }

    public static func verificationCode(_ input: String, length: Int = 6) -> String? {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (6...10).contains(length), value.utf8.count == length,
              value.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
        return value
    }
}
