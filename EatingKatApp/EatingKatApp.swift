import SwiftUI

@main
struct EatingKatApp: App {
    var body: some Scene {
        WindowGroup {
            DiaryTabs()
                .preferredColorScheme(.light)
        }
    }
}
