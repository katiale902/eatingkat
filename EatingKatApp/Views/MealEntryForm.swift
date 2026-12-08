import EatingKatCore
import EatingKatUI
import SwiftUI

struct MealEntryForm: View {
    private enum Page: Hashable {
        case foodPicker
        case catalogPortion(Int)
        case manualIngredient
    }

    let catalog: FoodDataCentralCatalog?
    let onSave: (MealEntry) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var path: [Page] = []
    @State private var draftID = UUID()
    @State private var consumedAt = Date()
    @State private var ingredients: [ConfirmedIngredient] = []
    @State private var search = ""
    @State private var saveFailed = false

    var body: some View {
        NavigationStack(path: $path) {
            Form {
                Section {
                    DatePicker("Date and time", selection: $consumedAt)
                }

                Section("Ingredients") {
                    ForEach(ingredients) { ingredient in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ingredient.name)
                            if let portion = ingredient.nutritionPortion {
                                Text("\(portion.grams, format: .number) g")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { ingredients.remove(atOffsets: $0) }

                    NavigationLink("Add ingredient", value: Page.foodPicker)
                }
            }
            .scrollContentBackground(.hidden)
            .background(EatingKatTheme.cream.ignoresSafeArea())
            .navigationTitle("Log meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save meal") {
                        do {
                            try onSave(MealEntry(id: draftID, consumedAt: consumedAt, ingredients: ingredients))
                            dismiss()
                        } catch {
                            saveFailed = true
                        }
                    }
                    .disabled(ingredients.isEmpty)
                }
            }
            .alert("Couldn’t save meal", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your draft is still open. Try saving it again.")
            }
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .foodPicker:
                    foodPicker
                case let .catalogPortion(id):
                    if let food = catalog?.food(id: id) {
                        IngredientConfirmation(food: food, onConfirm: addIngredient)
                    } else {
                        ContentUnavailableView("Food unavailable", systemImage: "fork.knife")
                    }
                case .manualIngredient:
                    IngredientConfirmation(food: nil, onConfirm: addIngredient)
                }
            }
        }
        .tint(EatingKatTheme.accentText)
    }

    private var matchingFoods: [FoodDataCentralCatalog.Food] {
        let terms = search.split(whereSeparator: \.isWhitespace)
        return (catalog?.foods ?? []).filter { food in
            terms.allSatisfy { food.name.localizedStandardContains(String($0)) }
        }
    }

    private var foodPicker: some View {
        List {
            Section("USDA foods") {
                if catalog == nil {
                    Text("The food catalog is unavailable.")
                } else if matchingFoods.isEmpty {
                    Text("No foods match your search.")
                } else {
                    ForEach(matchingFoods) { food in
                        NavigationLink(food.name, value: Page.catalogPortion(food.id))
                            .accessibilityIdentifier("catalog-food-\(food.id)")
                    }
                }
            }
            Section {
                NavigationLink("Enter ingredient manually", value: Page.manualIngredient)
            }
        }
        .scrollContentBackground(.hidden)
        .background(EatingKatTheme.cream.ignoresSafeArea())
        .navigationTitle("Find an ingredient")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search USDA foods")
    }

    private func addIngredient(_ ingredient: ConfirmedIngredient) {
        ingredients.append(ingredient)
        path.removeAll()
        search = ""
    }
}

private struct IngredientConfirmation: View {
    let food: FoodDataCentralCatalog.Food?
    let onConfirm: (ConfirmedIngredient) -> Void

    @Environment(\.locale) private var locale
    @State private var text = ""
    @FocusState private var isEditing: Bool

    private var ingredient: ConfirmedIngredient? {
        if let food {
            guard let portion = ConfirmedNutritionPortion(foodDataCentralID: food.id, gramText: text, locale: locale) else {
                return nil
            }
            return ConfirmedIngredient(name: food.name, nutritionPortion: portion)
        }

        let name = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : ConfirmedIngredient(name: name)
    }

    var body: some View {
        Form {
            if let food {
                Section("Selected food") {
                    Text(food.name)
                }
                Section {
                    TextField("Grams", text: $text)
                        .focused($isEditing)
                        .keyboardType(.decimalPad)
                        .accessibilityHint("Enter the weight of the portion you ate.")
                } header: {
                    Text("Portion")
                } footer: {
                    if !text.isEmpty && ingredient == nil {
                        Text("Enter a weight greater than zero.")
                            .foregroundStyle(EatingKatTheme.errorText)
                    }
                }
            } else {
                Section {
                    TextField("Ingredient name", text: $text)
                        .focused($isEditing)
                } footer: {
                    Text("Manual ingredients appear in your meal log without a nutrition estimate.")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(EatingKatTheme.cream.ignoresSafeArea())
        .navigationTitle(food == nil ? "Manual ingredient" : "Confirm portion")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Confirm ingredient") {
                    guard let ingredient else { return }
                    isEditing = false
                    onConfirm(ingredient)
                }
                .disabled(ingredient == nil)
            }
        }
    }
}
