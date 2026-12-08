import EatingKatCore
import EatingKatUI
import SwiftUI

struct MealEntryForm: View {
    let catalog: FoodDataCentralCatalog?
    let onSave: (MealEntry) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draftID = UUID()
    @State private var consumedAt = Date()
    @State private var ingredients: [ConfirmedIngredient] = []
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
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

                    NavigationLink {
                        IngredientPicker(catalog: catalog) { ingredients.append($0) }
                    } label: {
                        Text("Add ingredient")
                    }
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
        }
        .tint(EatingKatTheme.accentText)
    }
}

private struct IngredientPicker: View {
    private enum Choice {
        case catalog(FoodDataCentralCatalog.Food)
        case manual

        var food: FoodDataCentralCatalog.Food? {
            if case let .catalog(food) = self { return food }
            return nil
        }
    }

    let catalog: FoodDataCentralCatalog?
    let onConfirm: (ConfirmedIngredient) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var choice: Choice?

    var body: some View {
        if let choice {
            IngredientConfirmation(food: choice.food) {
                self.choice = nil
                search = ""
            } onConfirm: { ingredient in
                onConfirm(ingredient)
                dismiss()
            }
        } else {
            foodPicker
        }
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
                        Button {
                            choice = .catalog(food)
                        } label: {
                            Text(food.name)
                                .foregroundStyle(EatingKatTheme.ink)
                        }
                        .accessibilityIdentifier("catalog-food-\(food.id)")
                    }
                }
            }
            Section {
                Button("Enter ingredient manually") { choice = .manual }
            }
        }
        .scrollContentBackground(.hidden)
        .background(EatingKatTheme.cream.ignoresSafeArea())
        .navigationTitle("Find an ingredient")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search USDA foods")
    }
}

private struct IngredientConfirmation: View {
    let food: FoodDataCentralCatalog.Food?
    let onChange: () -> Void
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
            Section {
                Button("Choose a different ingredient", action: onChange)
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
