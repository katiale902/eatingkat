import EatingKatCore
import Foundation
import Observation
import SwiftData

@Model
private final class StoredMeal {
    @Attribute(.unique) var id: UUID
    var consumedAt: Date
    var ingredientData: Data
    var notes: String

    init(entry: MealEntry) throws {
        id = entry.id
        consumedAt = entry.consumedAt
        ingredientData = try JSONEncoder().encode(entry.ingredients)
        notes = entry.notes
    }

    func entry() throws -> MealEntry {
        MealEntry(
            id: id,
            consumedAt: consumedAt,
            ingredients: try JSONDecoder().decode([ConfirmedIngredient].self, from: ingredientData),
            notes: notes
        )
    }
}

@Model
private final class StoredSymptom {
    @Attribute(.unique) var id: UUID
    var data: Data
    init(entry: SymptomEntry) throws {
        id = entry.id
        data = try JSONEncoder().encode(entry)
    }
    func entry() throws -> SymptomEntry {
        try JSONDecoder().decode(SymptomEntry.self, from: data)
    }
}

@Model
private final class StoredCheckIn {
    @Attribute(.unique) var id: UUID
    var start: Date
    var end: Date

    init(start: Date, end: Date) {
        id = UUID()
        self.start = start
        self.end = end
    }
}

@MainActor
@Observable
final class LocalStore {
    private let container: ModelContainer
    private let context: ModelContext
    private(set) var meals: [MealEntry]
    private let symptomContainer: ModelContainer
    private let symptomContext: ModelContext
    private(set) var symptoms: [SymptomEntry]
    private(set) var checkIns: [SymptomFreeCheckIn]

    static func open() throws -> LocalStore {
        let support = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )
        let appDirectory = support.appendingPathComponent("EatingKat", isDirectory: true)
        var directory = appDirectory.appendingPathComponent("Diary", isDirectory: true)

        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let flag = arguments.firstIndex(of: "-eatingKatUITestStore"),
           let value = arguments.dropFirst(flag + 1).first,
           let id = UUID(uuidString: value) {
            directory = appDirectory
                .appendingPathComponent("UITests", isDirectory: true)
                .appendingPathComponent(id.uuidString, isDirectory: true)
        }
        #endif

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
        try protectDiaryFiles(in: directory)
        var attributes = URLResourceValues()
        attributes.isExcludedFromBackup = true
        try directory.setResourceValues(attributes)

        let schema = Schema([StoredMeal.self])
        let configuration = ModelConfiguration(
            "MealDiary",
            schema: schema,
            url: directory.appendingPathComponent("meals.store"),
            cloudKitDatabase: .none
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let symptomSchema = Schema([StoredSymptom.self, StoredCheckIn.self])
        let symptomConfiguration = ModelConfiguration(
            "SymptomDiary", schema: symptomSchema,
            url: directory.appendingPathComponent("symptoms.store"), cloudKitDatabase: .none
        )
        let symptomContainer = try ModelContainer(for: symptomSchema, configurations: [symptomConfiguration])
        try protectDiaryFiles(in: directory)
        return try LocalStore(container: container, symptomContainer: symptomContainer)
    }

    /// Apply the iOS protection class to existing stores and SQLite sidecars.
    /// The directory also supplies the protection default for newly created files.
    private static func protectDiaryFiles(in directory: URL) throws {
        let manager = FileManager.default
        let protection: [FileAttributeKey: Any] = [
            .protectionKey: FileProtectionType.completeUntilFirstUserAuthentication
        ]
        try manager.setAttributes(protection, ofItemAtPath: directory.path)
        for url in try manager.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey]) {
            let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
            guard values.isRegularFile == true, values.isSymbolicLink != true else { continue }
            try manager.setAttributes(protection, ofItemAtPath: url.path)
        }
    }

    private init(container: ModelContainer, symptomContainer: ModelContainer) throws {
        self.symptomContainer = symptomContainer
        let symptomContext = ModelContext(symptomContainer)
        symptomContext.autosaveEnabled = false
        self.symptomContext = symptomContext
        symptoms = try symptomContext.fetch(FetchDescriptor<StoredSymptom>()).map { try $0.entry() }.sorted { $0.startedAt > $1.startedAt }
        checkIns = try symptomContext.fetch(FetchDescriptor<StoredCheckIn>()).compactMap {
            SymptomFreeCheckIn(start: $0.start, end: $0.end, recordedAt: Date())
        }.sorted { $0.end > $1.end }
        self.container = container
        let context = ModelContext(container)
        context.autosaveEnabled = false
        self.context = context
        meals = try context.fetch(
            FetchDescriptor<StoredMeal>(sortBy: [SortDescriptor(\.consumedAt, order: .reverse)])
        ).map { try $0.entry() }
    }

    func save(_ meal: MealEntry) throws {
        context.insert(try StoredMeal(entry: meal))
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        // SwiftData upserts unique IDs, so a retry keeps one entry.
        meals.removeAll { $0.id == meal.id }
        meals.append(meal)
        meals.sort { $0.consumedAt > $1.consumedAt }
    }

    func delete(_ meal: MealEntry) throws {
        let id = meal.id
        let matches = try context.fetch(FetchDescriptor<StoredMeal>(predicate: #Predicate { $0.id == id }))
        for match in matches {
            context.delete(match)
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        meals.removeAll { $0.id == id }
    }

    func save(_ symptom: SymptomEntry) throws {
        symptomContext.insert(try StoredSymptom(entry: symptom))
        do { try symptomContext.save() }
        catch { symptomContext.rollback(); throw error }
        symptoms.removeAll { $0.id == symptom.id }
        symptoms.append(symptom)
        symptoms.sort { $0.startedAt > $1.startedAt }
    }

    func delete(_ symptom: SymptomEntry) throws {
        let id = symptom.id
        let matches = try symptomContext.fetch(FetchDescriptor<StoredSymptom>(predicate: #Predicate { $0.id == id }))
        for match in matches { symptomContext.delete(match) }
        do { try symptomContext.save() }
        catch { symptomContext.rollback(); throw error }
        symptoms.removeAll { $0.id == id }
    }

    func saveCheckIn(_ entry: SymptomFreeCheckIn) throws {
        symptomContext.insert(StoredCheckIn(start: entry.start, end: entry.end))
        do { try symptomContext.save() }
        catch { symptomContext.rollback(); throw error }
        checkIns.append(entry)
        checkIns.sort { $0.end > $1.end }
    }

    func deleteCheckIn(_ entry: SymptomFreeCheckIn) throws {
        let records = try symptomContext.fetch(FetchDescriptor<StoredCheckIn>())
        for record in records where record.start == entry.start && record.end == entry.end {
            symptomContext.delete(record)
        }
        do { try symptomContext.save() }
        catch { symptomContext.rollback(); throw error }
        checkIns.removeAll { $0 == entry }
    }

    /// Erases both local diary stores. Persisted deletions are verified before
    /// updating the visible snapshots. If a save fails, the error is surfaced
    /// and the user must retry rather than seeing a false success.
    func eraseDiary() throws {
        let storedMeals = try context.fetch(FetchDescriptor<StoredMeal>())
        let storedSymptoms = try symptomContext.fetch(FetchDescriptor<StoredSymptom>())
        let storedCheckIns = try symptomContext.fetch(FetchDescriptor<StoredCheckIn>())
        for checkIn in storedCheckIns { symptomContext.delete(checkIn) }
        for meal in storedMeals { context.delete(meal) }
        for symptom in storedSymptoms { symptomContext.delete(symptom) }

        // These are separate SwiftData databases, not one atomic transaction.
        // Save both, then fetch again. If one save fails, retain the visible
        // state until the user can retry and explain the partial-delete risk.
        do {
            try context.save()
            try symptomContext.save()
        } catch {
            context.rollback()
            symptomContext.rollback()
            throw error
        }
        let remainingMeals = try context.fetch(FetchDescriptor<StoredMeal>())
        let remainingSymptoms = try symptomContext.fetch(FetchDescriptor<StoredSymptom>())
        let remainingCheckIns = try symptomContext.fetch(FetchDescriptor<StoredCheckIn>())
        guard remainingMeals.isEmpty && remainingSymptoms.isEmpty && remainingCheckIns.isEmpty else {
            throw DiaryErasureError.recordsRemain
        }
        meals = []
        symptoms = []
        checkIns = []
    }

    enum DiaryErasureError: LocalizedError {
        case recordsRemain
        var errorDescription: String? {
            "Some diary records may still be present. Please try again."
        }
    }
}
