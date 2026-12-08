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

@MainActor
@Observable
final class LocalStore {
    private let container: ModelContainer
    private let context: ModelContext
    private(set) var meals: [MealEntry]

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

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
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
        return try LocalStore(container: container)
    }

    private init(container: ModelContainer) throws {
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
}
