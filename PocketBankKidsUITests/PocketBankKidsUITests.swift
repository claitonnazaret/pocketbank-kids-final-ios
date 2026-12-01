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
        app.buttons["Entrar no Cofre 🔑"].tap()

        XCTAssertTrue(app.staticTexts["Digite um e-mail válido."].waitForExistence(timeout: 2))

        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].press(forDuration: 1.0)
        app.menuItems["Select All"].tap()
        app.textFields["E-mail"].typeText("login-\(UUID().uuidString)@example.com")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].press(forDuration: 1.0)
        app.menuItems["Select All"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["Entrar no Cofre 🔑"].tap()

        XCTAssertTrue(app.staticTexts["Conta não encontrada. Cadastre-se primeiro!"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testRegistrationRequiresNameAndValidPassword() throws {
        let app = launchLoggedOutApp()
        app.buttons["Criar Conta"].tap()

        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("ui-\(UUID().uuidString)@example.com")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("123")
        app.buttons["Começar Aventura 🚀"].tap()

        XCTAssertTrue(app.staticTexts["A senha deve ter pelo menos 4 caracteres."].waitForExistence(timeout: 2))

        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].press(forDuration: 1.0)
        app.menuItems["Select All"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["Começar Aventura 🚀"].tap()

        XCTAssertTrue(app.staticTexts["Digite o nome da criança."].waitForExistence(timeout: 2))
    }

    @MainActor
    func testRegisterAndEnterDashboard() throws {
        let app = launchLoggedOutApp()
        let credentials = registerUser(app, name: "Ana UI")

        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Minhas Metas 🎯"].waitForExistence(timeout: 5))

        app.buttons["Sair"].tap()
        XCTAssertTrue(app.buttons["Entrar no Cofre 🔑"].waitForExistence(timeout: 3))

        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText(credentials.email)
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText(credentials.password)
        app.buttons["Entrar no Cofre 🔑"].tap()

        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testCreateGoalAndContributeToIt() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Meta UI")

        app.buttons["Guardar"].tap()
        app.buttons["Nova Meta 🎯"].tap()

        app.textFields["Nome da Meta (ex. Bicicleta)"].tap()
        app.textFields["Nome da Meta (ex. Bicicleta)"].typeText("Bicicleta")
        app.textFields["Valor em R$ (ex: 20.00)"].tap()
        app.textFields["Valor em R$ (ex: 20.00)"].typeText("100")
        app.buttons["Criar Meta"].tap()

        XCTAssertTrue(app.staticTexts["Bicicleta"].waitForExistence(timeout: 5))

        app.staticTexts["Bicicleta"].tap()
        XCTAssertTrue(app.staticTexts["Detalhe da Meta"].waitForExistence(timeout: 3))
        app.buttons["R$ 50"].tap()
        app.buttons["Confirmar Aporte de R$ 50 🚀"].tap()

        XCTAssertTrue(app.staticTexts["Bicicleta"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testQuickDepositUpdatesBalanceAndHistory() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Deposito UI")

        app.buttons["Guardar"].tap()
        let origin = app.textFields["Origem (ex. Mesada, Troco)"]
        XCTAssertTrue(origin.waitForExistence(timeout: 3))
        origin.tap()
        origin.typeText("Mesada UI")

        app.textFields["Valor em R$ (ex: 20.00)"].tap()
        app.textFields["Valor em R$ (ex: 20.00)"].typeText("10")
        app.buttons["Confirmar Depósito (+XP)"].tap()

        app.buttons["Extrato"].tap()
        XCTAssertTrue(app.navigationBars["Extrado do Cofrinho"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Bônus de Boas-Vindas 🎉"].waitForExistence(timeout: 3))
    }

    @MainActor
    func testNavigationToHistoryRankingAndMissions() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Navegacao UI")

        app.buttons["Extrato"].tap()
        XCTAssertTrue(app.navigationBars["Extrado do Cofrinho"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["Ranking"].tap()
        XCTAssertTrue(app.navigationBars["Ranking Familiar 🏆"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Navegacao UI (Você)"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["Missões"].tap()
        XCTAssertTrue(app.navigationBars["Missões Diárias (API)"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testCompleteMissionAndReturnToDashboard() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Missao UI")

        app.buttons["Missões"].tap()
        XCTAssertTrue(app.navigationBars["Missões Diárias (API)"].waitForExistence(timeout: 5))

        let completeButtons = app.buttons.matching(identifier: "Completar")
        if completeButtons.count > 0 {
            completeButtons.element(boundBy: 0).tap()
            XCTAssertTrue(app.staticTexts["Resgatada"].waitForExistence(timeout: 5))
        } else {
            XCTAssertTrue(app.staticTexts["Nenhuma missão disponível"].waitForExistence(timeout: 5)
                || app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Ops! Algo deu errado'")).count > 0)
        }

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Missao UI"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLogoutReturnsToAuthentication() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Logout UI")

        XCTAssertTrue(app.buttons["Sair"].waitForExistence(timeout: 5))
        app.buttons["Sair"].tap()

        XCTAssertTrue(app.buttons["Entrar no Cofre 🔑"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 3))
    }

    private struct Credentials {
        let email: String
        let password: String
    }

    @MainActor
    @discardableResult
    private func registerUser(_ app: XCUIApplication, name: String) -> Credentials {
        app.buttons["Criar Conta"].tap()
        app.textFields["Nome da Criança"].tap()
        app.textFields["Nome da Criança"].typeText(name)

        let email = "ui-\(UUID().uuidString)@example.com"
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText(email)

        let password = "1234"
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText(password)
        app.buttons["Começar Aventura 🚀"].tap()

        XCTAssertTrue(app.staticTexts["Olá, \(name)!"].waitForExistence(timeout: 5))
        return Credentials(email: email, password: password)
    }

    @MainActor
    private func launchLoggedOutApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        if app.buttons["Sair"].waitForExistence(timeout: 2) {
            app.buttons["Sair"].tap()
        }
        return app
    }
}
