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

    let store: LocalStore

    @State private var selectedTab: Tab = .today
    @State private var isLoggingMeal = false
    @State private var mealToDelete: MealEntry?
    @State private var isConfirmingDelete = false
    @State private var deleteFailed = false

    private let catalog = try? FoodDataCentralCatalog.bundled()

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
            MealEntryForm(catalog: catalog, onSave: store.save)
        }
        .confirmationDialog("Delete this meal?", isPresented: $isConfirmingDelete, titleVisibility: .visible, presenting: mealToDelete) { meal in
            Button("Delete meal", role: .destructive) {
                do {
                    try store.delete(meal)
                } catch {
                    deleteFailed = true
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("The meal and its nutrition estimates will be removed from your diary.")
        }
        .alert("Couldn’t delete meal", isPresented: $deleteFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The meal is still in your diary. Try deleting it again.")
        }
    }

    private var mealLog: some View {
        DiaryCard {
            Text("Meal log")
        } content: {
            if store.meals.isEmpty {
                Text("No meals logged yet.")
            } else {
                ForEach(store.meals) { meal in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(meal.consumedAt, format: .dateTime.month().day().hour().minute())
                            .font(.subheadline.weight(.semibold))
                        Text(meal.ingredients.map(\.name).joined(separator: " · "))
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("meal-log-entry")

                    Button("Delete meal", role: .destructive) {
                        mealToDelete = meal
                        isConfirmingDelete = true
                    }
                    .buttonStyle(DiaryButtonStyle(.secondary))
                    .accessibilityIdentifier("delete-meal")
                }
            }

            Button("Log meal") { isLoggingMeal = true }
                .buttonStyle(DiaryButtonStyle())

        }
    }

    private var nutrition: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let catalog, !store.meals.isEmpty {
                ForEach(store.meals) { meal in
                    let estimate = catalog.estimate(for: meal)
                    DiaryCard {
                        Text(meal.consumedAt, format: .dateTime.month().day().hour().minute())
                    } content: {
                        nutrientEstimate("Protein", identifier: "nutrition-protein", estimate: estimate.proteinGrams, unit: "g")
                        nutrientEstimate("Fiber", identifier: "nutrition-fiber", estimate: estimate.fiberGrams, unit: "g")
                        nutrientEstimate("Dietary iron", identifier: "nutrition-iron", estimate: estimate.ironMilligrams, unit: "mg")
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
        identifier: String,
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
        .accessibilityIdentifier(identifier)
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
