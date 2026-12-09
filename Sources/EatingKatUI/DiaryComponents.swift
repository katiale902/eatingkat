#if canImport(SwiftUI)
import EatingKatCore
import SwiftUI

public enum EatingKatTheme {
    public static let ink = color(BrandPalette.ink)
    public static let cream = color(BrandPalette.cream)
    public static let blush = color(BrandPalette.blush)
    public static let rose = color(BrandPalette.rose)
    public static let white = color(BrandPalette.white)
    public static let accentText = color(BrandPalette.accentText)
    public static let warningText = color(BrandPalette.warningText)
    public static let errorText = color(BrandPalette.errorText)

    static let inset: CGFloat = 16
    static let radius: CGFloat = 22
    static let minimumTarget: CGFloat = 44

    private static func color(_ hex: Int) -> Color {
        Color(
            .sRGB,
            red: Double((hex >> 16) & 255) / 255,
            green: Double((hex >> 8) & 255) / 255,
            blue: Double(hex & 255) / 255,
            opacity: 1
        )
    }
}

public struct DiaryCard<Title: View, Content: View>: View {
    private let title: Title
    private let content: Content

    public init(@ViewBuilder title: () -> Title, @ViewBuilder content: () -> Content) {
        self.title = title()
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            title
                .font(.system(.title3, design: .rounded, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            content
                .font(.body)
        }
        .foregroundStyle(EatingKatTheme.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(EatingKatTheme.inset)
        .background(EatingKatTheme.white, in: RoundedRectangle(cornerRadius: EatingKatTheme.radius))
        .overlay {
            RoundedRectangle(cornerRadius: EatingKatTheme.radius)
                .strokeBorder(EatingKatTheme.blush.opacity(0.6))
                .allowsHitTesting(false)
        }
    }
}

public struct DiaryButtonStyle: ButtonStyle {
    public enum Kind { case primary, secondary }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    private let kind: Kind

    public init(_ kind: Kind = .primary) {
        self.kind = kind
    }

    public func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule()
        let isDestructive = configuration.role == .destructive
        let isPrimary = kind == .primary && !isDestructive
        let foreground = isDestructive ? EatingKatTheme.errorText : (isPrimary ? EatingKatTheme.ink : EatingKatTheme.accentText)

        configuration.label
            .font(.system(.body, design: .rounded, weight: .semibold))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(minWidth: EatingKatTheme.minimumTarget, minHeight: EatingKatTheme.minimumTarget)
            .foregroundStyle(foreground)
            .background(isPrimary ? EatingKatTheme.blush : EatingKatTheme.cream, in: shape)
            .overlay {
                shape.strokeBorder(isPrimary ? EatingKatTheme.accentText : foreground)
                    .allowsHitTesting(false)
            }
            .contentShape(shape)
            .opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1) : 0.65)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

public struct DiaryNotice<Content: View>: View {
    public enum Tone { case information, warning, urgent }

    private let tone: Tone
    private let content: Content

    public init(_ tone: Tone = .information, @ViewBuilder content: () -> Content) {
        self.tone = tone
        self.content = content()
    }

    public var body: some View {
        let appearance = appearance
        Label {
            content
        } icon: {
            Image(systemName: appearance.symbol)
                .accessibilityHidden(true)
        }
        .font(.body)
        .foregroundStyle(appearance.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(EatingKatTheme.cream, in: RoundedRectangle(cornerRadius: 12))
    }

    private var appearance: (symbol: String, color: Color) {
        switch tone {
        case .information: ("info.circle", EatingKatTheme.accentText)
        case .warning: ("exclamationmark.triangle", EatingKatTheme.warningText)
        case .urgent: ("exclamationmark.circle", EatingKatTheme.errorText)
        }
    }
}
#endif
