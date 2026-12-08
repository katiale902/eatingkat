import EatingKatUI
import SwiftUI

@main
struct EatingKatApp: App {
    @State private var store: LocalStore?
    @State private var storeUnavailable = false

    var body: some Scene {
        WindowGroup {
            Group {
                if let store {
                    DiaryTabs(store: store)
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
