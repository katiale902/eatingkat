import EatingKatUI
import SwiftUI
import UIKit

@main
struct EatingKatApp: App {
    @AppStorage("hasCompletedWelcome") private var hasCompletedWelcome = false
    @State private var store: LocalStore?
    @State private var storeUnavailable = false

    var body: some Scene {
        WindowGroup {
            Group {
                if let store {
                    if hasCompletedWelcome || !store.meals.isEmpty {
                        DiaryTabs(store: store)
                    } else {
                        WelcomeView { hasCompletedWelcome = true }
                    }
                } else if storeUnavailable {
                    ContentUnavailableView {
                        Label("Diary unavailable", systemImage: "exclamationmark.circle")
                    } description: {
                        Text("Eating Kat couldn’t open your saved meals. Try again.")
                    } actions: {
                        Button("Try again", action: openStore)
                            .buttonStyle(DiaryButtonStyle())
                    }
                } else {
                    ProgressView("Opening meal diary")
                        .task { openStore() }
                }
            }
            .preferredColorScheme(.light)
        }
    }

    private func openStore() {
        do {
            store = try LocalStore.open()
            storeUnavailable = false
        } catch {
            storeUnavailable = true
        }
    }
}


private struct WelcomeView: View {
    @AppStorage("preferredDisplayName") private var displayName = ""
    @State private var draftName = ""
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                DiaryMascot(maxWidth: 300)
                Text("Welcome to Eating Kat")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .accessibilityAddTraits(.isHeader)
                Text("A little more understanding, one meal at a time.")
                Text("What should we call you?")
                    .font(.headline)
                TextField("First name or nickname (optional)", text: $draftName)
                    .textContentType(.nickname)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: draftName) { _, value in
                        if value.count > 60 { draftName = String(value.prefix(60)) }
                    }
                    .accessibilityIdentifier("welcome-nickname")
                Text("Your diary is stored on this device. No account or permissions are needed to start.")
                    .font(.subheadline)
                Button("Start my diary") {
                    displayName = String(draftName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
                    onContinue()
                }
                .buttonStyle(DiaryButtonStyle())
                .accessibilityIdentifier("welcome-continue")
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(EatingKatTheme.cream.ignoresSafeArea())
        .foregroundStyle(EatingKatTheme.ink)
        .onAppear { draftName = displayName }
    }
}


struct DiaryMascot: View {
    let maxWidth: CGFloat

    private static let image = Bundle.main.url(forResource: "eating-kat-master", withExtension: "png")
        .flatMap { UIImage(contentsOfFile: $0.path) }

    var body: some View {
        if let image = Self.image {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .mask {
                    LinearGradient(stops: fade(inset: 0.10), startPoint: .leading, endPoint: .trailing)
                        .mask {
                            LinearGradient(stops: fade(inset: 0.08), startPoint: .top, endPoint: .bottom)
                        }
                }
                .frame(maxWidth: maxWidth)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
        }
    }

    private func fade(inset: CGFloat) -> [Gradient.Stop] {
        [
            .init(color: .clear, location: 0),
            .init(color: .black, location: inset),
            .init(color: .black, location: 1 - inset),
            .init(color: .clear, location: 1)
        ]
    }
}
