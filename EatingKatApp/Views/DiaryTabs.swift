import EatingKatCore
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
    @State private var meals: [MealEntry] = []
    @State private var isLoggingMeal = false

    private let catalog = try? FoodDataCentralCatalog.bundled()

    private var recentMeals: [MealEntry] {
        meals.sorted { $0.consumedAt > $1.consumedAt }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            screen("Today") {
                today
            }
            .tabItem { Label("Today", systemImage: "calendar") }
            .tag(Tab.today)

            screen("Meals") {
                mealLog
            }
            .tabItem { Label("Meals", systemImage: "fork.knife") }
            .tag(Tab.meals)

            screen("Nutrition") {
                nutrition
            }
            .tabItem { Label("Nutrition", systemImage: "leaf") }
            .tag(Tab.nutrition)
        }
        .tint(EatingKatTheme.accentText)
        .sheet(isPresented: $isLoggingMeal) {
            MealEntryForm(catalog: catalog) { meals.append($0) }
        }
    }

    private var mealLog: some View {
        DiaryCard {
            Text("Meal log")
        } content: {
            if meals.isEmpty {
                Text("No meals logged yet.")
            } else {
                ForEach(recentMeals) { meal in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(meal.consumedAt, format: .dateTime.month().day().hour().minute())
                            .font(.subheadline.weight(.semibold))
                        Text(meal.ingredients.map(\.name).joined(separator: " · "))
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            Button("Log meal") { isLoggingMeal = true }
                .buttonStyle(DiaryButtonStyle())

            Text("Entries are cleared when the app restarts.")
                .font(.footnote)
        }
    }

    private var nutrition: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let catalog, !meals.isEmpty {
                ForEach(recentMeals) { meal in
                    let estimate = catalog.estimate(for: meal)
                    DiaryCard {
                        Text(meal.consumedAt, format: .dateTime.month().day().hour().minute())
                    } content: {
                        nutrientEstimate("Protein", estimate: estimate.proteinGrams, unit: "g")
                        nutrientEstimate("Fiber", estimate: estimate.fiberGrams, unit: "g")
                        nutrientEstimate("Dietary iron", estimate: estimate.ironMilligrams, unit: "mg")
                    }
                }

                DiaryNotice {
                    Text("Estimates use USDA food composition data. Blood iron is measured separately.")
                }
            } else {
                DiaryCard {
                    Text("Estimated totals")
                } content: {
                    if catalog == nil {
                        Text("Nutrition estimates are unavailable.")
                    } else {
                        Text("Log a meal to see estimates.")
                    }
                }
            }
        }
    }

    private func nutrientEstimate(
        _ label: LocalizedStringKey,
        estimate: NutritionEstimate,
        unit: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .fontWeight(.semibold)

            if let amount = estimate.knownAmount {
                if amount > 0 && amount < 0.01 {
                    Text("Less than \(0.01, format: .number) \(unit)")
                } else {
                    Text("\(amount, format: .number.precision(.fractionLength(0...2))) \(unit)")
                }
                if !estimate.isComplete {
                    Text("Partial estimate · \(estimate.coveredIngredientCount) of \(estimate.totalIngredientCount) ingredients")
                        .font(.footnote)
                }
            } else {
                Text("Unavailable")
            }
        }
        .accessibilityElement(children: .combine)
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
