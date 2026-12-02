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
