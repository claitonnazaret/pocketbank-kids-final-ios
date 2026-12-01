import XCTest

final class PocketBankKidsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLoginScreenShowsValidationForInvalidEmail() throws {
        let app = launchLoggedOutApp()

        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("email-invalido")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["Entrar no Cofre 🔑"].tap()

        XCTAssertTrue(app.staticTexts["Digite um e-mail válido."].waitForExistence(timeout: 2))
    }

    @MainActor
    func testRegistrationScreenRequiresChildName() throws {
        let app = launchLoggedOutApp()
        app.buttons["Criar Conta"].tap()

        let nameField = app.textFields["Nome da Criança"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2))
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("ui-\(UUID().uuidString)@example.com")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["Começar Aventura 🚀"].tap()

        XCTAssertTrue(app.staticTexts["Digite o nome da criança."].waitForExistence(timeout: 2))
    }

    @MainActor
    func testRegisterDepositAndOpenHistory() throws {
        let app = launchLoggedOutApp()
        let childName = "UI Test"
        app.buttons["Criar Conta"].tap()
        app.textFields["Nome da Criança"].tap()
        app.textFields["Nome da Criança"].typeText(childName)
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("ui-\(UUID().uuidString)@example.com")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["Começar Aventura 🚀"].tap()

        XCTAssertTrue(app.staticTexts["Olá, \(childName)!"].waitForExistence(timeout: 5))
        app.buttons["Guardar"].tap()

        let sourceField = app.textFields["Origem (ex. Mesada, Troco)"]
        XCTAssertTrue(sourceField.waitForExistence(timeout: 3))
        sourceField.tap()
        sourceField.typeText("Mesada UI")
        let amountField = app.textFields["Valor em R$ (ex: 20.00)"]
        amountField.tap()
        amountField.typeText("10")
        app.buttons["Confirmar Depósito (+XP)"].tap()

        app.buttons["Extrato"].tap()
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLogoutReturnsToLoginScreen() throws {
        let app = launchLoggedOutApp()
        let childName = "Logout UI"
        app.buttons["Criar Conta"].tap()
        app.textFields["Nome da Criança"].tap()
        app.textFields["Nome da Criança"].typeText(childName)
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("ui-\(UUID().uuidString)@example.com")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["Começar Aventura 🚀"].tap()

        let logoutButton = app.buttons["Sair"]
        XCTAssertTrue(logoutButton.waitForExistence(timeout: 5))
        logoutButton.tap()

        XCTAssertTrue(app.buttons["Entrar no Cofre 🔑"].waitForExistence(timeout: 3))
    }

    @MainActor
    private func launchLoggedOutApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()

        // A sessão fica persistida em UserDefaults. Terminar a sessão aqui mantém
        // os testes independentes da ordem em que o XCTest os executa.
        let logoutButton = app.buttons["Sair"]
        if logoutButton.waitForExistence(timeout: 2) {
            logoutButton.tap()
        }
        return app
    }
}
