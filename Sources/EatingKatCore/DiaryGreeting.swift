import Foundation

public enum DiaryGreeting {
    public static func message(name: String, hour: Int) -> String {
        let greeting: String
        switch hour {
        case 5..<12: greeting = "Good morning"
        case 12..<17: greeting = "Good afternoon"
        case 17..<22: greeting = "Good evening"
        default: greeting = "Good night"
        }
        let preferred = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
        return preferred.isEmpty ? greeting + "." : greeting + ", " + preferred + "."
    }
}
