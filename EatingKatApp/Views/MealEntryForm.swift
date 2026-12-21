import AVFoundation
import EatingKatCore
import EatingKatUI
import SwiftUI
import PhotosUI
import UIKit
import ImageIO

struct MealEntryForm: View {
    let catalog: FoodDataCentralCatalog?
    let onSave: (MealEntry) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draftID = UUID()
    @State private var consumedAt = Date()
    @State private var ingredients: [ConfirmedIngredient] = []
    @State private var saveFailed = false
    @State private var photoItem: PhotosPickerItem?
    @State private var preview: UIImage?
    @State private var photoFailed = false
    @State private var photoResultItem: PhotosPickerItem?
    @State private var candidate = ""
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var voice = EnglishMealSpeechRecorder()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Date and time", selection: $consumedAt)
                }

                Section("Meal photo (optional)") {
                    PhotosPicker(selection: $photoItem, matching: .images, photoLibrary: .shared()) {
                        Label("Choose meal photo", systemImage: "photo")
                    }
                    if photoItem != nil && photoResultItem != photoItem {
                        VStack(alignment: .leading, spacing: 8) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.secondary.opacity(0.12))
                                .frame(height: 160)
                                .overlay {
                                    Image(systemName: "photo")
                                        .font(.title)
                                        .foregroundStyle(.secondary)
                                }
                                .accessibilityHidden(true)
                            ProgressView("Opening photo…")
                                .accessibilityIdentifier("meal-photo-loading")
                        }
                    } else if let preview, photoItem != nil {
                        Image(uiImage: preview)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 220)
                            .accessibilityLabel("Selected meal photo")
                        TextField("Food you can identify", text: $candidate)
                        Button("Confirm visible food") {
                            if let suggestion = FoodSuggestion(label: candidate) {
                                ingredients.append(suggestion.confirmedIngredient())
                                candidate = ""
                            }
                        }
                        .disabled(FoodSuggestion(label: candidate) == nil)
                    }
                    if photoItem != nil && photoResultItem == photoItem && photoFailed {
                        Text("Could not open this photo. You can still log your meal manually.")
                            .accessibilityIdentifier("meal-photo-error")
                    }
                    if photoItem != nil {
                        Button("Remove photo", role: .destructive) {
                            photoItem = nil
                            photoResultItem = nil
                            self.preview = nil
                            photoFailed = false
                            candidate = ""
                        }
                        .accessibilityIdentifier("meal-photo-remove")
                    }
                    Text("Photo review is manual for now. Photos are not saved in the diary or sent to an Eating Kat server. Hidden ingredients and allergens cannot be determined from an image.")
                        .font(.footnote)
                }

                Section("Describe meal aloud (English)") {
                    if voice.isRecording {
                        Label("Listening on this device", systemImage: "waveform")
                            .foregroundStyle(.secondary)
                    }
                    Button {
                        if voice.isRecording || voice.isStarting { voice.stop() }
                        else { Task { await voice.start() } }
                    } label: {
                        Label(voice.isStarting ? "Cancel microphone setup" : (voice.isRecording ? "Stop recording" : "Start English dictation"),
                              systemImage: voice.isRecording ? "stop.circle" : "mic")
                    }
                    .accessibilityIdentifier("meal-voice-toggle")
                    TextField("Review or edit what you said", text: $voice.transcript, axis: .vertical)
                        .lineLimit(2...5)
                        .disabled(voice.isRecording || voice.isStarting)
                        .accessibilityIdentifier("meal-voice-transcript")
                    Text("The transcript is a temporary draft. To log the meal, add each food under Ingredients and confirm it. Audio is not saved. Dictation is available only when on-device English recognition is supported.")
                        .font(.footnote)
                    if let issue = voice.message {
                        Text(issue).font(.footnote).foregroundStyle(.secondary)
                    }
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
            .task(id: photoItem) {
                let selected = photoItem
                guard !Task.isCancelled else { return }
                photoResultItem = nil
                preview = nil
                photoFailed = false
                candidate = ""
                guard let selected else { return }
                do {
                    guard let data = try await selected.loadTransferable(type: Data.self),
                          data.count <= 25_000_000,
                          let source = CGImageSourceCreateWithData(data as CFData, nil),
                          let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                            kCGImageSourceCreateThumbnailFromImageAlways: true,
                            kCGImageSourceCreateThumbnailWithTransform: true,
                            kCGImageSourceThumbnailMaxPixelSize: 1024
                          ] as CFDictionary) else {
                        if !Task.isCancelled && photoItem == selected {
                            photoFailed = true
                            photoResultItem = selected
                        }
                        return
                    }
                    guard !Task.isCancelled, photoItem == selected else { return }
                    preview = UIImage(cgImage: image)
                    photoResultItem = selected
                } catch {
                    if !Task.isCancelled && photoItem == selected {
                        photoFailed = true
                        photoResultItem = selected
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
        .onDisappear { voice.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { voice.stop() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in
            voice.stop()
        }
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
