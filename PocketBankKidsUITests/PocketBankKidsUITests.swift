import XCTest

final class PocketBankKidsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLoginScreenValidationAndIncorrectPassword() throws {
        let app = launchLoggedOutApp()

        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))

        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("email-invalido")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("123")
        app.buttons["auth_submit_button"].tap()

        XCTAssertTrue(app.staticTexts["Digite um e-mail válido."].waitForExistence(timeout: 2))

        replaceText(in: app.textFields["E-mail"], with: "login-\(UUID().uuidString)@example.com", in: app)
        replaceText(in: app.secureTextFields["Senha (mín. 4 dígitos)"], with: "1234", in: app)
        app.buttons["auth_submit_button"].tap()

        XCTAssertTrue(app.staticTexts["Conta não encontrada. Cadastre-se primeiro!"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testRegistrationRequiresNameAndValidPassword() throws {
        let app = launchLoggedOutApp()
        app.buttons["auth_register_mode_button"].tap()

        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("ui-\(UUID().uuidString)@example.com")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("123")
        app.buttons["auth_submit_button"].tap()

        XCTAssertTrue(app.staticTexts["A senha deve ter pelo menos 4 caracteres."].waitForExistence(timeout: 2))

        replaceText(in: app.secureTextFields["Senha (mín. 4 dígitos)"], with: "1234", in: app)
        app.buttons["auth_submit_button"].tap()

        XCTAssertTrue(app.staticTexts["Digite o nome da criança."].waitForExistence(timeout: 2))
    }

    @MainActor
    func testRegisterAndEnterDashboard() throws {
        var app = launchLoggedOutApp()
        let credentials = registerUser(app, name: "Ana UI")

        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Minhas Metas 🎯"].waitForExistence(timeout: 5))

        app.terminate()
        app = launchLoggedOutApp()
        app.buttons["auth_login_mode_button"].tap()
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText(credentials.email)
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText(credentials.password)
        app.buttons["auth_submit_button"].tap()

        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testCreateGoalAndContributeToIt() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Meta UI")

        XCTAssertTrue(app.buttons["dashboard_guardar_button"].waitForExistence(timeout: 5))
        app.buttons["dashboard_guardar_button"].tap()

        XCTAssertTrue(app.navigationBars["Guardar Moedas"].waitForExistence(timeout: 5))
        app.buttons["goal_mode_button"].tap()

        let titleField = app.textFields["text-origem"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5))
        titleField.tap()
        titleField.typeText("Bicicleta")

        let amountField = app.textFields["textfield-valor"]
        amountField.tap()
        amountField.typeText("100")
        app.buttons["add_goal_or_deposit_submit_button"].tap()

        let bicicletaCard = app.staticTexts["Bicicleta"]
        XCTAssertTrue(bicicletaCard.waitForExistence(timeout: 5))
        bicicletaCard.tap()

        XCTAssertTrue(app.navigationBars["Detalhe da Meta"].waitForExistence(timeout: 3))
        app.buttons["R$ 50"].tap()
        app.buttons["Confirmar Aporte de R$ 50 🚀"].tap()
        XCTAssertTrue(app.staticTexts["Bicicleta"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testQuickDepositUpdatesBalanceAndHistory() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Deposito UI")

        XCTAssertTrue(app.buttons["dashboard_guardar_button"].waitForExistence(timeout: 5))
        app.buttons["dashboard_guardar_button"].tap()

        XCTAssertTrue(app.navigationBars["Guardar Moedas"].waitForExistence(timeout: 5))
        let origin = app.textFields["text-origem"]
        XCTAssertTrue(origin.waitForExistence(timeout: 5))
        origin.tap()
        origin.typeText("Mesada UI")

        let amount = app.textFields["textfield-valor"]
        amount.tap()
        amount.typeText("10")
        app.buttons["add_goal_or_deposit_submit_button"].tap()

        let extratoButton = app.buttons["dashboard_history_button"]
        XCTAssertTrue(extratoButton.waitForExistence(timeout: 5))
        extratoButton.tap()

        XCTAssertTrue(app.navigationBars["Extrato do Cofrinho"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Bônus de Boas-Vindas 🎉"].waitForExistence(timeout: 3))
    }

    @MainActor
    func testNavigationToHistoryRankingAndMissions() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Navegacao UI")

        let extratoButton = app.buttons["dashboard_history_button"]
        XCTAssertTrue(extratoButton.waitForExistence(timeout: 5))
        extratoButton.tap()
        XCTAssertTrue(app.navigationBars["Extrato do Cofrinho"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let rankingButton = app.buttons["dashboard_ranking_button"]
        XCTAssertTrue(rankingButton.waitForExistence(timeout: 5))
        rankingButton.tap()
        XCTAssertTrue(app.navigationBars["Ranking Familiar 🏆"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Navegacao UI (Você)"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let missoesButton = app.buttons["dashboard_missions_button"]
        XCTAssertTrue(missoesButton.waitForExistence(timeout: 5))
        missoesButton.tap()
        XCTAssertTrue(app.navigationBars["Missões Diárias (API)"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testCompleteMissionAndReturnToDashboard() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Missao UI")

        let missoesButton = app.buttons["dashboard_missions_button"]
        XCTAssertTrue(missoesButton.waitForExistence(timeout: 5))
        missoesButton.tap()

        XCTAssertTrue(app.navigationBars["Missões Diárias (API)"].waitForExistence(timeout: 5))

        let firstCompleteButton = app.buttons.matching(NSPredicate(format: "label == 'Completar'")).firstMatch
        if firstCompleteButton.waitForExistence(timeout: 5) {
            firstCompleteButton.tap()
            XCTAssertTrue(app.staticTexts["Resgatada"].waitForExistence(timeout: 5))
        } else {
            let emptyState = app.staticTexts["Nenhuma missão disponível"].exists
            let errorState = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Ops! Algo deu errado'")).count > 0
            XCTAssertTrue(emptyState || errorState)
        }

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Olá, Missao UI!"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLogoutReturnsToAuthentication() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Logout UI")

        let sairButton = app.buttons["dashboard_logout_button"]
        XCTAssertTrue(sairButton.waitForExistence(timeout: 5))
        sairButton.tap()

        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["auth_submit_button"].waitForExistence(timeout: 5))
    }

    private struct Credentials {
        let email: String
        let password: String
    }

    @MainActor
    @discardableResult
    private func registerUser(_ app: XCUIApplication, name: String) -> Credentials {
        app.buttons["auth_register_mode_button"].tap()
        app.textFields["Nome da Criança"].tap()
        app.textFields["Nome da Criança"].typeText(name)
        let email = "ui-\(UUID().uuidString)@example.com"
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText(email)
        let password = "1234"
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText(password)
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Olá, \(name)!"].waitForExistence(timeout: 5))
        return Credentials(email: email, password: password)
    }

    @MainActor
    private func launchLoggedOutApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()
        let sairButton = app.buttons["dashboard_logout_button"]
        if sairButton.waitForExistence(timeout: 2) {
            sairButton.tap()
        }
        return app
    }

    private func replaceText(in field: XCUIElement, with value: String, in app: XCUIApplication) {
        field.tap()
        field.press(forDuration: 1.0)
        if app.menuItems["Select All"].waitForExistence(timeout: 2) {
            app.menuItems["Select All"].tap()
            field.typeText(value)
        } else {
            let currentValue = (field.value as? String) ?? ""
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: currentValue.count) + value)
        }
    }
}
