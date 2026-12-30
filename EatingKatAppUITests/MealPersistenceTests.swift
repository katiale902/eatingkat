import XCTest

final class MealPersistenceTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testMealAndEstimatesSurviveRelaunchAndDeletionPersists() {
        let app = XCUIApplication()
        app.launchArguments = [
            "-eatingKatUITestStore", UUID().uuidString,
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US"
        ]
        app.launch()
        completeWelcomeIfNeeded(in: app)

        selectTab("Meals", in: app)
        XCTAssertTrue(app.staticTexts["No meals logged yet."].exists)
        selectTab("Today", in: app)
        tap(app.buttons["Log meal"])
        tap(app.buttons["Add ingredient"])

        let search = app.searchFields.firstMatch
        tap(search)
        search.typeText("yogurt greek")
        tap(app.buttons["catalog-food-330137"])

        let grams = app.textFields["Grams"]
        tap(grams)
        grams.typeText("100")
        let confirm = app.buttons["Confirm ingredient"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        XCTAssertTrue(confirm.isEnabled, app.debugDescription)
        tap(confirm)
        XCTAssertTrue(app.navigationBars["Log meal"].waitForExistence(timeout: 10), app.debugDescription)

        tap(app.buttons["Add ingredient"])
        tap(search)
        search.typeText("fictional dressing")
        XCTAssertTrue(app.staticTexts["No foods match your search."].waitForExistence(timeout: 10))
        tap(app.buttons["Enter ingredient manually"])

        let name = app.textFields["Ingredient name"]
        tap(name)
        name.typeText("Test dressing")
        tap(app.buttons["Confirm ingredient"])
        tap(app.buttons["Save meal"])
        assertSavedMeal(in: app)
        assertEstimates(in: app)

        app.terminate()
        app.launch()
        completeWelcomeIfNeeded(in: app)
        selectTab("Meals", in: app)
        assertSavedMeal(in: app)
        assertEstimates(in: app)

        selectTab("Meals", in: app)
        tap(app.buttons["delete-meal"])
        tap(app.sheets.firstMatch.buttons["Delete meal"])
        XCTAssertTrue(app.staticTexts["No meals logged yet."].waitForExistence(timeout: 10))

        app.terminate()
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["Meals"].waitForExistence(timeout: 10), app.debugDescription)
        selectTab("Meals", in: app)
        XCTAssertTrue(app.staticTexts["No meals logged yet."].waitForExistence(timeout: 10))
        XCTAssertFalse(element("meal-log-entry", in: app).exists)
        selectTab("Nutrition", in: app)
        XCTAssertTrue(app.staticTexts["Log a meal to see estimates."].waitForExistence(timeout: 10))
    }


    func testEraseAllDiaryRecordsSurvivesRelaunch() {
        let app = XCUIApplication()
        app.launchArguments = [
            "-eatingKatUITestStore", UUID().uuidString,
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US"
        ]
        app.launch()
        completeWelcomeIfNeeded(in: app)

        selectTab("Meals", in: app)
        tap(app.buttons["Log meal"])
        tap(app.buttons["Add ingredient"])
        let search = app.searchFields.firstMatch
        tap(search)
        search.typeText("fictional erase test")
        tap(app.buttons["Enter ingredient manually"])
        let name = app.textFields["Ingredient name"]
        tap(name)
        name.typeText("Synthetic erase test food")
        tap(app.buttons["Confirm ingredient"])
        tap(app.buttons["Save meal"])
        XCTAssertTrue(element("meal-log-entry", in: app).waitForExistence(timeout: 10))

        selectTab("Today", in: app)
        tap(app.buttons["Check in"])
        tap(app.buttons["Log symptom"])
        tap(app.buttons["Save symptom"])
        selectTab("Symptoms", in: app)
        XCTAssertTrue(app.staticTexts["Stomach pain"].waitForExistence(timeout: 10))

        selectTab("Today", in: app)
        tap(app.buttons["diary-settings"])
        tap(app.buttons["erase-diary"])
        tap(app.buttons["Cancel"])
        tap(app.navigationBars["Diary settings"].buttons.firstMatch)
        selectTab("Meals", in: app)
        XCTAssertTrue(element("meal-log-entry", in: app).waitForExistence(timeout: 10))
        selectTab("Symptoms", in: app)
        XCTAssertTrue(app.staticTexts["Stomach pain"].waitForExistence(timeout: 10))
        selectTab("Today", in: app)
        tap(app.buttons["diary-settings"])
        tap(app.buttons["erase-diary"])
        tap(app.buttons["Erase all meals and symptoms"])
        XCTAssertTrue(app.alerts["Diary erased"].waitForExistence(timeout: 10))
        tap(app.alerts.buttons["OK"])

        selectTab("Symptoms", in: app)
        XCTAssertTrue(app.staticTexts["No symptoms recorded yet."].waitForExistence(timeout: 10))
        selectTab("Meals", in: app)
        XCTAssertTrue(app.staticTexts["No meals logged yet."].waitForExistence(timeout: 10))

        app.terminate()
        app.launch()
        completeWelcomeIfNeeded(in: app)
        selectTab("Symptoms", in: app)
        XCTAssertTrue(app.staticTexts["No symptoms recorded yet."].waitForExistence(timeout: 10))
        selectTab("Meals", in: app)
        XCTAssertTrue(app.staticTexts["No meals logged yet."].waitForExistence(timeout: 10))
    }


    // Run only on a disposable simulator using a unique synthetic diary.
    func testLargeTextNavigationAndMealEntryAccessibility() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-eatingKatUITestStore", UUID().uuidString,
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US",
            "-preferredDisplayName", "Test Reader",
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"
        ]
        app.launch()
        completeWelcomeIfNeeded(in: app)

        for tab in ["Today", "Meals", "Symptoms", "Nutrition", "Insights"] {
            XCTAssertTrue(app.tabBars.buttons[tab].waitForExistence(timeout: 10), "Missing tab: \(tab)")
            selectTab(tab, in: app)
            XCTAssertTrue(app.tabBars.buttons[tab].isSelected, "Navigation did not select \(tab)")
            try app.performAccessibilityAudit()
        }

        selectTab("Meals", in: app)
        XCTAssertTrue(app.staticTexts["No meals logged yet."].waitForExistence(timeout: 10))
        tap(app.buttons["Log meal"])
        XCTAssertTrue(app.navigationBars["Log meal"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Save meal"].isEnabled, "Empty meal must not be saved")
        try app.performAccessibilityAudit()
        tap(app.buttons["Cancel"])
        XCTAssertTrue(app.staticTexts["No meals logged yet."].waitForExistence(timeout: 10))
    }

    private func completeWelcomeIfNeeded(in app: XCUIApplication) {
        let welcome = app.buttons["welcome-continue"]
        let meals = app.tabBars.buttons["Meals"]
        let either = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            welcome.exists || meals.exists
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [either], timeout: 15), .completed)
        if welcome.exists { tap(welcome) }
        XCTAssertTrue(meals.waitForExistence(timeout: 10))
    }

    private func assertSavedMeal(in app: XCUIApplication) {
        let entry = element("meal-log-entry", in: app)
        XCTAssertTrue(entry.waitForExistence(timeout: 10))
        XCTAssertTrue(entry.label.contains("Yogurt, Greek, plain, nonfat"))
        XCTAssertTrue(entry.label.contains("Test dressing"))
    }

    private func assertEstimates(in app: XCUIApplication) {
        selectTab("Nutrition", in: app)

        let protein = element("nutrition-protein", in: app)
        XCTAssertTrue(protein.waitForExistence(timeout: 10))
        XCTAssertTrue(protein.label.contains("10.3"))
        XCTAssertTrue(protein.label.contains("1 of 2 ingredients"))

        let fiber = element("nutrition-fiber", in: app)
        XCTAssertTrue(fiber.exists)
        XCTAssertTrue(fiber.label.contains("Unavailable"))

        let iron = element("nutrition-iron", in: app)
        XCTAssertTrue(iron.exists)
        XCTAssertTrue(iron.label.contains("0.07"))
    }

    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func selectTab(_ title: String, in app: XCUIApplication) {
        tap(app.tabBars.buttons[title])
    }

    private func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), file: file, line: line)
        element.tap()
    }
}
