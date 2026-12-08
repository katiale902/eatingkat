import EatingKatUI
import SwiftUI
import UIKit

struct DiaryTabs: View {
    private enum Tab: Hashable {
        case today
        case meals
        case nutrition
    }

    @State private var selectedTab: Tab = .today

    var body: some View {
        TabView(selection: $selectedTab) {
            screen("Today") {
                today
            }
            .tabItem { Label("Today", systemImage: "calendar") }
            .tag(Tab.today)

            screen("Meals") {
                DiaryCard {
                    Text("Meal log")
                } content: {
                    Text("No meals logged yet.")
                }
            }
            .tabItem { Label("Meals", systemImage: "fork.knife") }
            .tag(Tab.meals)

            screen("Nutrition") {
                DiaryCard {
                    Text("Estimated totals")
                } content: {
                    Text("Log a meal to see estimates.")
                }
            }
            .tabItem { Label("Nutrition", systemImage: "leaf") }
            .tag(Tab.nutrition)
        }
        .tint(EatingKatTheme.accentText)
    }

    private var today: some View {
        DiaryCard {
            Text("Eat. Notice. Understand.")
        } content: {
            if let url = Bundle.main.url(forResource: "eating-kat-master", withExtension: "png"),
               let logo = UIImage(contentsOfFile: url.path) {
                Image(uiImage: logo)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 360)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
            }

            Text("A food diary for noticing how you feel.")

            Button("View meals") {
                selectedTab = .meals
            }
            .buttonStyle(DiaryButtonStyle())
        }
    }

    private func screen<Content: View>(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        NavigationStack {
            ScrollView {
                content()
                    .frame(maxWidth: 560)
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .top)
            }
            .background(EatingKatTheme.cream.ignoresSafeArea())
            .foregroundStyle(EatingKatTheme.ink)
            .navigationTitle(title)
            .toolbarBackground(EatingKatTheme.cream, for: .navigationBar, .tabBar)
            .toolbarBackground(.visible, for: .navigationBar, .tabBar)
        }
    }
}
