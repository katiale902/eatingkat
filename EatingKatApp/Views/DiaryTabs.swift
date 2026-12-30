import EatingKatCore
import EatingKatUI
import SwiftUI

struct DiaryTabs: View {
    private enum Tab: Hashable {
        case today
        case meals
        case symptoms
        case nutrition
        case insights
    }

    private enum CheckInForm: String, Identifiable {
        case symptom
        case symptomFree

        var id: String { rawValue }
    }

    let store: LocalStore

    @AppStorage("preferredDisplayName") private var displayName = ""
    @State private var selectedTab: Tab = .today
    @State private var isLoggingMeal = false
    @State private var isChoosingCheckIn = false
    @State private var checkInForm: CheckInForm?
    @State private var mealToDelete: MealEntry?
    @State private var isConfirmingDelete = false
    @State private var deleteFailed = false
    @State private var isConfirmingErase = false
    @State private var eraseFailed = false
    @State private var erased = false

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

            screen("Symptoms") {
                SymptomDiaryView(store: store) { isChoosingCheckIn = true }
            }
            .tabItem { Label("Symptoms", systemImage: "waveform.path.ecg") }
            .tag(Tab.symptoms)

            screen("Nutrition") {
                nutrition
            }
            .tabItem { Label("Nutrition", systemImage: "leaf") }
            .tag(Tab.nutrition)

            screen("Insights") {
                MealSymptomInsights(store: store)
            }
            .tabItem { Label("Insights", systemImage: "chart.bar.xaxis") }
            .tag(Tab.insights)
        }
        .tint(EatingKatTheme.accentText)
        .confirmationDialog("How are you feeling?", isPresented: $isChoosingCheckIn, titleVisibility: .visible) {
            Button("Log symptom") { checkInForm = .symptom }
                .accessibilityIdentifier("log-symptom")
            Button("Record symptom-free period") { checkInForm = .symptomFree }
                .accessibilityIdentifier("log-check-in")
            Button("Cancel", role: .cancel) {}
        }
        .sheet(item: $checkInForm) { form in
            switch form {
            case .symptom: SymptomEntryForm(onSave: store.save)
            case .symptomFree: SymptomFreeForm(onSave: store.saveCheckIn)
            }
        }
        .sheet(isPresented: $isLoggingMeal) {
            MealEntryForm(catalog: catalog) { meal in
                try store.save(meal)
                selectedTab = .meals
            }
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
        VStack(alignment: .leading, spacing: 16) {
            Button("Log meal") { isLoggingMeal = true }
                .buttonStyle(DiaryButtonStyle())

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
            }
        }
    }

    private var nutrition: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let catalog, !store.meals.isEmpty {
                TimelineView(.periodic(from: .now, by: 60)) { timeline in
                    let summary = catalog.recentWeek(meals: store.meals, asOf: timeline.date, calendar: .autoupdatingCurrent)
                    DiaryCard {
                        Text("Last 7 calendar days")
                    } content: {
                        Text("\(summary.mealCount) recorded meals")
                        nutrientEstimate("Protein", identifier: "weekly-protein", estimate: summary.nutrients.proteinGrams, unit: "g")
                        nutrientEstimate("Fiber", identifier: "weekly-fiber", estimate: summary.nutrients.fiberGrams, unit: "g")
                        nutrientEstimate("Dietary iron", identifier: "weekly-iron", estimate: summary.nutrients.ironMilligrams, unit: "mg")
                        Text("Recorded food only, including today so far. Missing meals are unknown. These totals cannot establish nutrient deficiency.")
                            .font(.footnote)
                    }
                }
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
                        Button("View meal log") { selectedTab = .meals }
                            .buttonStyle(DiaryButtonStyle(.secondary))
                    } else {
                        Text("Log a meal to see estimates.")
                        Button("Log meal") { isLoggingMeal = true }
                            .buttonStyle(DiaryButtonStyle())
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
        VStack(alignment: .leading, spacing: 16) {
            DiaryCard {
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    Text(DiaryGreeting.message(name: displayName, hour: Calendar.autoupdatingCurrent.component(.hour, from: context.date)))
                }
            } content: {
                DiaryMascot(maxWidth: 360)
                Text("A food diary for noticing how you feel.")
                Button("Log meal") { isLoggingMeal = true }
                    .buttonStyle(DiaryButtonStyle())
                Button("Check in") { isChoosingCheckIn = true }
                    .buttonStyle(DiaryButtonStyle(.secondary))
            }

            DiaryCard {
                Text("Your diary")
            } content: {
                Button("View meals") { selectedTab = .meals }
                    .buttonStyle(DiaryButtonStyle(.secondary))
                NavigationLink {
                    diarySettings
                } label: {
                    Text("Diary settings")
                        .frame(minHeight: 44)
                }
                .accessibilityIdentifier("diary-settings")
            }
        }
    }

    private var diarySettings: some View {
        ScrollView {
            DiaryCard {
                Text("Diary on this device")
            } content: {
                Text("Preferred name (optional)").font(.headline)
                TextField("Preferred name (optional)", text: $displayName)
                    .textContentType(.nickname)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("preferred-name")
                    .onChange(of: displayName) { _, value in
                        if value.count > 60 { displayName = String(value.prefix(60)) }
                    }
                if !displayName.isEmpty {
                    Button("Remove preferred name") { displayName = "" }
                        .buttonStyle(DiaryButtonStyle(.secondary))
                }
                Text("Your nickname is stored in local app preferences. You can change or clear it anytime.")
                    .font(.footnote)
                Divider()
                Button("Erase my diary", role: .destructive) {
                    isConfirmingErase = true
                }
                .buttonStyle(DiaryButtonStyle(.secondary))
                .accessibilityIdentifier("erase-diary")
                Text("Permanently delete all saved meals, symptoms and check-ins, and clear your nickname. This cannot be undone.")
                    .font(.footnote)
            }
            .frame(maxWidth: 560)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(EatingKatTheme.cream.ignoresSafeArea())
        .navigationTitle("Diary settings")
        .confirmationDialog("Erase your entire diary?", isPresented: $isConfirmingErase, titleVisibility: .visible) {
            Button("Erase all meals and symptoms", role: .destructive) {
                do {
                    try store.eraseDiary()
                    displayName = ""
                    erased = true
                } catch {
                    eraseFailed = true
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently removes all meals, symptom entries, check-ins and their nutrition and timeline views from this device, and clears your nickname. This cannot be undone.")
        }
        .alert("Diary erase incomplete", isPresented: $eraseFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Some records may remain if one local database could not be saved. Review the diary and try again.")
        }
        .alert("Diary erased", isPresented: $erased) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your meals, symptoms, check-ins and nickname have been cleared from this device.")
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


private struct SymptomDiaryView: View {
    let store: LocalStore
    let onCheckIn: () -> Void
    @State private var checkInToDelete: SymptomFreeCheckIn?
    @State private var confirmingCheckInDeletion = false
    @State private var checkInDeleteFailed = false
    @State private var pendingDeletion: SymptomEntry?
    @State private var confirmingDeletion = false
    @State private var failed = false

    var body: some View {
        DiaryCard {
            Text("How are you feeling?")
        } content: {
            Button("Check in", action: onCheckIn)
                .buttonStyle(DiaryButtonStyle())
            ForEach(Array(store.checkIns.enumerated()), id: \.offset) { _, entry in
                VStack(alignment: .leading, spacing: 4) {
                    Text("Symptom-free period").fontWeight(.semibold)
                    Text("From \(entry.start.formatted(.dateTime.month().day().hour().minute()))")
                    Text("Until \(entry.end.formatted(.dateTime.month().day().hour().minute()))")
                    Button("Delete check-in", role: .destructive) {
                        checkInToDelete = entry
                        confirmingCheckInDeletion = true
                    }
                }
            }
            if store.symptoms.isEmpty {
                Text("No symptoms recorded yet.")
            }
            ForEach(store.symptoms) { symptom in
                VStack(alignment: .leading, spacing: 4) {
                    Text(symptom.symptomName).fontWeight(.semibold)
                    Text(symptom.startedAt, format: .dateTime.month().day().hour().minute())
                    Text("Severity: \(symptom.severity) of 5")
                    if !symptom.notes.isEmpty { Text(symptom.notes) }
                    Button("Delete symptom", role: .destructive) {
                        pendingDeletion = symptom
                        confirmingDeletion = true
                    }
                }
                .accessibilityIdentifier("symptom-entry")
            }
            DiaryNotice(.urgent) {
                Text("If you have trouble breathing, throat swelling or faintness, seek emergency help immediately. This diary is not a diagnosis.")
            }
        }
        .confirmationDialog("Delete this check-in?", isPresented: $confirmingCheckInDeletion, presenting: checkInToDelete) { entry in
            Button("Delete check-in", role: .destructive) {
                do { try store.deleteCheckIn(entry) }
                catch { checkInDeleteFailed = true }
            }
        }
        .alert("Could not delete check-in", isPresented: $checkInDeleteFailed) {
            Button("OK", role: .cancel) {}
        }
        .confirmationDialog("Delete this symptom?", isPresented: $confirmingDeletion, presenting: pendingDeletion) { symptom in
            Button("Delete symptom", role: .destructive) {
                do { try store.delete(symptom) }
                catch { failed = true }
            }
        }
        .alert("Could not delete symptom", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        }
    }
}

private struct SymptomFreeForm: View {
    let onSave: (SymptomFreeCheckIn) throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var start = Date().addingTimeInterval(-3600)
    @State private var end = Date()
    @State private var failed = false

    var body: some View {
        NavigationStack {
            Form {
                Text("Choose a period you remember being symptom-free. Leave uncertain periods unrecorded.")
                DatePicker("From", selection: $start, in: ...Date())
                DatePicker("Until", selection: $end, in: ...Date())
                Text("Choose an elapsed period of up to 25 hours. This is a personal observation, not a medical finding.")
                    .font(.footnote)
                if end <= start || end.timeIntervalSince(start) > 25 * 3600 {
                    DiaryNotice(.warning) {
                        Text("Set the end after the start and choose a period no longer than 25 hours.")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(EatingKatTheme.cream.ignoresSafeArea())
            .tint(EatingKatTheme.accentText)
            .navigationTitle("Symptom-free check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save check-in") {
                        guard let entry = SymptomFreeCheckIn(start: start, end: end, recordedAt: Date()) else { return }
                        do { try onSave(entry); dismiss() }
                        catch { failed = true }
                    }
                    .disabled(SymptomFreeCheckIn(start: start, end: end, recordedAt: Date()) == nil)
                }
            }
            .alert("Could not save check-in", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
        }
    }
}

private struct SymptomEntryForm: View {
    let onSave: (SymptomEntry) throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = "Stomach pain"
    @State private var customName = ""
    @State private var startedAt = Date()
    @State private var severity = 1
    @State private var notes = ""
    @State private var failed = false
    private let choices = ["Stomach pain", "Hives", "Bloating", "Nausea", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                Picker("Symptom", selection: $name) {
                    ForEach(choices, id: \.self) { Text($0) }
                }
                if name == "Other" {
                    TextField("Symptom name", text: $customName)
                }
                DatePicker("Started at", selection: $startedAt, in: ...Date())
                Picker("Severity (self-reported)", selection: $severity) {
                    ForEach(1...5, id: \.self) { value in
                        Text(value == 1 ? "1 – Mild" : value == 5 ? "5 – Severe" : String(value)).tag(value)
                    }
                }
                TextField("Optional notes", text: $notes, axis: .vertical)
                Text("Severity is your own description, not a medical assessment. Seek emergency help for breathing difficulty, throat swelling or faintness.")
                    .font(.footnote)
            }
            .scrollContentBackground(.hidden)
            .background(EatingKatTheme.cream.ignoresSafeArea())
            .tint(EatingKatTheme.accentText)
            .navigationTitle("Log symptom")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save symptom") {
                        guard let entry = SymptomEntry(startedAt: startedAt, symptomName: name == "Other" ? customName : name, severity: severity, notes: notes) else { return }
                        do { try onSave(entry); dismiss() }
                        catch { failed = true }
                    }
                    .disabled(name == "Other" && customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .alert("Could not save symptom", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
        }
    }
}


private struct MealSymptomInsights: View {
    let store: LocalStore
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TimelineView(.periodic(from: .now, by: 60)) { timeline in
                let observations = store.meals.map { meal in
                    MealFollowUp.status(for: meal, symptoms: store.symptoms,
                                        checkIns: store.checkIns, asOf: timeline.date)
                }
                DiaryCard {
                    Text("Meal follow-up coverage")
                } content: {
                    Text("Recorded observations during the 24 hours after each meal. These are not allergy risks or evidence that a food is safe.")
                        .font(.footnote)
                    Text("Symptoms reported: \(observations.filter { $0 == .reportedSymptom }.count)")
                    Text("Explicitly symptom-free: \(observations.filter { $0 == .explicitlySymptomFree }.count)")
                    Text("Unknown or incomplete: \(observations.filter { $0 == .unknown }.count)")
                    if store.meals.isEmpty {
                        Text("Log a meal to see its follow-up.")
                    }
                    ForEach(store.meals) { meal in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(meal.consumedAt, format: .dateTime.month().day().hour().minute())
                                .font(.subheadline.weight(.semibold))
                            Text(meal.ingredients.map(\.name).joined(separator: " · "))
                            Text(followUpLabel(MealFollowUp.status(for: meal, symptoms: store.symptoms,
                                checkIns: store.checkIns, asOf: timeline.date)))
                                .font(.footnote)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Text("A symptom may follow multiple meals. Missing observations are not symptom-free periods.")
                        .font(.footnote)
                }
            }
            precedingMeals
            DiaryCard {
                Text("Share with your clinician")
            } content: {
                NavigationLink("Preview diary report") {
                    ClinicianReportPreview(store: store)
                }
                Text("Review sensitive information before sharing. No report is sent automatically.").font(.footnote)
            }
        }
    }

    private func followUpLabel(_ status: MealFollowUpStatus) -> String {
        switch status {
        case .reportedSymptom: return "Symptoms reported"
        case .explicitlySymptomFree: return "Explicitly symptom-free"
        case .unknown: return "Unknown or incomplete"
        }
    }

    private var precedingMeals: some View {
        DiaryCard {
            Text("Meals before symptoms")
        } content: {
            Text("Recorded meals in the 24 hours before each reported symptom. Timing alone does not identify a trigger.")
                .font(.footnote)
            if store.symptoms.isEmpty {
                Text("Log a symptom to see its preceding meals.")
            }
            ForEach(store.symptoms) { symptom in
                VStack(alignment: .leading, spacing: 8) {
                    Text(symptom.symptomName).fontWeight(.semibold)
                    Text(symptom.startedAt, format: .dateTime.month().day().hour().minute())
                    let preceding = SymptomTimeline.precedingMeals(for: symptom, meals: store.meals)
                    if preceding.isEmpty {
                        Text("No meals recorded in this interval.").font(.footnote)
                    }
                    ForEach(preceding) { meal in
                        Text(meal.consumedAt, format: .dateTime.month().day().hour().minute())
                            .font(.subheadline)
                        Text(meal.ingredients.map(\.name).joined(separator: " · "))
                    }
                }
                Divider()
            }
            Text("Unrecorded meals and symptoms are unknown. Do not deliberately eat a suspected trigger to test this diary.")
                .font(.footnote)
        }
    }
}


private struct ClinicianReportPreview: View {
    let store: LocalStore
    @State private var includeNotes = false
    @State private var days = 7

    var body: some View {
        let report = DiaryReport.text(meals: store.meals, symptoms: store.symptoms,
            checkIns: store.checkIns, asOf: Date(), days: days,
            calendar: .autoupdatingCurrent, includeNotes: includeNotes)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Report period", selection: $days) {
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                }.pickerStyle(.segmented)
                Toggle("Include personal notes", isOn: $includeNotes)
                Text("Sharing sends a copy outside Eating Kat. The recipient or selected app may retain it.")
                    .font(.footnote)
                ShareLink(item: report) {
                    Label("Share report", systemImage: "square.and.arrow.up")
                }
                Text(report).font(.body).textSelection(.enabled)
            }.padding()
        }.navigationTitle("Diary report")
    }
}
