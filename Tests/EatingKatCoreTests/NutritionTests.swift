import Foundation
import XCTest
@testable import EatingKatCore

final class NutritionTests: XCTestCase {
    func testBundledCatalogHasStableIDsAndPreparationNames() throws {
        let catalog = try FoodDataCentralCatalog.bundled()
        XCTAssertEqual(catalog.releaseDate, "2026-10-29")
        XCTAssertEqual(catalog.foods.count, 13)
        XCTAssertEqual(Set(catalog.foods.map(\.id)).count, catalog.foods.count)
        XCTAssertEqual(catalog.food(id: 2512380)?.name, "Rice, brown, long grain, unenriched, raw")
        XCTAssertEqual(catalog.food(id: 2644288)?.nutrientsPer100Grams.proteinGrams, 7.02)
        XCTAssertNil(catalog.food(id: 2644288)?.nutrientsPer100Grams.fiberGrams)
    }

    func testScalesConfirmedPortionsAndReportsCoveragePerNutrient() throws {
        let catalog = try FoodDataCentralCatalog.bundled()
        let meal = MealEntry(consumedAt: Date(timeIntervalSince1970: 0), ingredients: [
            ConfirmedIngredient(
                name: "Broccoli",
                nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: 747447, grams: 50)
            ),
            ConfirmedIngredient(
                name: "Plain Greek yogurt",
                nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: 330137, grams: 125)
            )
        ])

        let estimate = catalog.estimate(for: meal)

        XCTAssertEqual(try XCTUnwrap(estimate.proteinGrams.knownAmount), 14.16, accuracy: 0.00001)
        XCTAssertTrue(estimate.proteinGrams.isComplete)
        XCTAssertEqual(try XCTUnwrap(estimate.fiberGrams.knownAmount), 1.2, accuracy: 0.00001)
        XCTAssertEqual(estimate.fiberGrams.coveredIngredientCount, 1)
        XCTAssertEqual(estimate.fiberGrams.totalIngredientCount, 2)
        XCTAssertFalse(estimate.fiberGrams.isComplete)
        XCTAssertEqual(try XCTUnwrap(estimate.ironMilligrams.knownAmount), 0.4325, accuracy: 0.00001)
    }

    func testMissingAndExplicitZeroStayDistinct() throws {
        let catalog = try FoodDataCentralCatalog.bundled()
        let yogurt = ConfirmedIngredient(
            name: "Whole milk yogurt",
            nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: 2259793, grams: 100)
        )

        let estimate = catalog.estimate(for: MealEntry(consumedAt: Date(), ingredients: [yogurt]))

        XCTAssertEqual(estimate.ironMilligrams.knownAmount, 0)
        XCTAssertTrue(estimate.ironMilligrams.isComplete)
        XCTAssertNil(estimate.fiberGrams.knownAmount)
        XCTAssertEqual(estimate.fiberGrams.coveredIngredientCount, 0)
        XCTAssertFalse(estimate.fiberGrams.isComplete)
    }

    func testSkipsUnconfirmedUnknownAndInvalidPortions() throws {
        let catalog = try FoodDataCentralCatalog.bundled()
        let ingredients = [
            ConfirmedIngredient(name: "Broccoli"),
            ConfirmedIngredient(
                name: "Unknown",
                nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: -1, grams: 100)
            ),
            ConfirmedIngredient(
                name: "Broccoli",
                nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: 747447, grams: -10)
            ),
            ConfirmedIngredient(
                name: "Broccoli",
                nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: 747447, grams: .infinity)
            )
        ]

        let estimate = catalog.estimate(for: MealEntry(consumedAt: Date(), ingredients: ingredients))

        XCTAssertNil(estimate.proteinGrams.knownAmount)
        XCTAssertEqual(estimate.proteinGrams.coveredIngredientCount, 0)
        XCTAssertEqual(estimate.proteinGrams.totalIngredientCount, 4)
        XCTAssertFalse(catalog.estimate(for: MealEntry(consumedAt: Date(), ingredients: [])).proteinGrams.isComplete)
    }

    func testPortionEntryUsesLocalDecimalSeparators() {
        let us = Locale(identifier: "en_US")
        let france = Locale(identifier: "fr_FR")
        let arabic = Locale(identifier: "ar_EG")

        XCTAssertEqual(ConfirmedNutritionPortion(foodDataCentralID: 1, gramText: " 12.5 ", locale: us)?.grams, 12.5)
        XCTAssertEqual(ConfirmedNutritionPortion(foodDataCentralID: 1, gramText: "12,5", locale: france)?.grams, 12.5)
        XCTAssertEqual(ConfirmedNutritionPortion(foodDataCentralID: 1, gramText: "١٢٫٥", locale: arabic)?.grams, 12.5)
        XCTAssertEqual(ConfirmedNutritionPortion(foodDataCentralID: 1, gramText: ".5", locale: us)?.grams, 0.5)
    }

    func testPortionEntryRejectsInvalidOrAmbiguousWeights() {
        let us = Locale(identifier: "en_US")
        for text in ["", " ", ".", "0", "-20", "12 g", "12.5.5", "1e3", "1,250", "NaN", "∞"] {
            XCTAssertNil(ConfirmedNutritionPortion(foodDataCentralID: 1, gramText: text, locale: us), text)
        }
    }

    func testOldIngredientsDecodeAndConfirmedPortionsRoundTrip() throws {
        let previous = Data(#"{"id":"7F51E66D-066A-40DD-9411-30B0C451A62A","name":"Broccoli"}"#.utf8)
        let oldIngredient = try JSONDecoder().decode(ConfirmedIngredient.self, from: previous)
        XCTAssertEqual(oldIngredient.name, "Broccoli")
        XCTAssertNil(oldIngredient.nutritionPortion)

        let ingredient = ConfirmedIngredient(
            name: "Broccoli",
            nutritionPortion: ConfirmedNutritionPortion(foodDataCentralID: 747447, grams: 75)
        )
        let encoded = try JSONEncoder().encode(ingredient)
        XCTAssertEqual(try JSONDecoder().decode(ConfirmedIngredient.self, from: encoded), ingredient)
    }
}
