import XCTest

final class PocketBankKidsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLoginValidationsAndUnknownAccount() {
        let app = launchLoggedOutApp()
        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))

        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("email-invalido")
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("123")
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Digite um e-mail válido."].waitForExistence(timeout: 2))

        replaceText(in: app.textFields["E-mail"], with: "nao-existe-\(UUID().uuidString)@example.com", in: app)
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["A senha deve ter pelo menos 4 caracteres."].waitForExistence(timeout: 2))

        replaceText(in: app.secureTextFields["Senha (mín. 4 dígitos)"], with: "1234", in: app)
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Conta não encontrada. Cadastre-se primeiro!"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testRegistrationValidationAndDuplicateEmail() {
        let app = launchLoggedOutApp()
        app.buttons["auth_register_mode_button"].tap()

        let email = "ui-\(UUID().uuidString)@example.com"
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText(email)
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("123")
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["A senha deve ter pelo menos 4 caracteres."].waitForExistence(timeout: 2))

        replaceText(in: app.secureTextFields["Senha (mín. 4 dígitos)"], with: "1234", in: app)
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Digite o nome da criança."].waitForExistence(timeout: 2))

        app.textFields["Nome da Criança"].tap()
        app.textFields["Nome da Criança"].typeText("Ana UI")
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))

        app.buttons["dashboard_logout_button"].tap()
        XCTAssertTrue(app.buttons["auth_register_mode_button"].waitForExistence(timeout: 5))
        app.buttons["auth_register_mode_button"].tap()
        replaceText(in: app.textFields["Nome da Criança"], with: "Outra Criança", in: app)
        replaceText(in: app.textFields["E-mail"], with: email, in: app)
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("1234")
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Este email já está cadastrado."].waitForExistence(timeout: 5))
    }

    @MainActor
    func testRegisterLoginAndLogout() {
        var app = launchLoggedOutApp()
        let credentials = registerUser(app, name: "Ana UI")

        XCTAssertTrue(app.staticTexts["Minhas Metas 🎯"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Meu Primeiro Jogo"].exists)
        XCTAssertTrue(app.staticTexts["Saldo total no Cofrinho"].exists)

        app.terminate()
        app = launchLoggedOutApp()
        app.buttons["auth_login_mode_button"].tap()
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText(credentials.email)
        app.secureTextFields["Senha (mín. 4 dígitos)"].tap()
        app.secureTextFields["Senha (mín. 4 dígitos)"].typeText("9999")
        app.buttons["auth_submit_button"].tap()
        XCTAssertTrue(app.staticTexts["Senha incorreta."].waitForExistence(timeout: 5))

        replaceText(in: app.secureTextFields["Senha (mín. 4 dígitos)"], with: credentials.password, in: app)
        app.buttons["auth_submit_button"].tap()

        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
        app.buttons["dashboard_logout_button"].tap()
        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testQuickDepositAndTransactionCategoryFilter() {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Depósito UI")

        app.buttons["dashboard_guardar_button"].tap()
        XCTAssertTrue(app.navigationBars["Guardar Moedas"].waitForExistence(timeout: 3))
        tapModalSubmit(in: app)
        XCTAssertTrue(app.navigationBars["Guardar Moedas"].exists)

        app.textFields["text-origem"].tap()
        app.textFields["text-origem"].typeText("Mesada UI")
        app.textFields["textfield-valor"].tap()
        app.textFields["textfield-valor"].typeText("30")
        tapModalSubmit(in: app)

        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 5))
        app.buttons["dashboard_history_button"].tap()
        XCTAssertTrue(app.navigationBars["Extrato do Cofrinho"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 3))

        app.segmentedControls.buttons["Missão"].tap()
        XCTAssertTrue(app.staticTexts["Nenhum registro encontrado"].waitForExistence(timeout: 3))
        app.segmentedControls.buttons["Depósito"].tap()
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 3))
        app.segmentedControls.buttons["Todos"].tap()
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 3))

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["dashboard_guardar_button"].tap()
        app.textFields["textfield-valor"].tap()
        app.textFields["textfield-valor"].typeText("5")
        tapModalSubmit(in: app)
        XCTAssertTrue(
            app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS %@", "Depósito no Cofrinho")
            ).firstMatch.waitForExistence(timeout: 5)
        )
    }

    @MainActor
    func testCreateGoalCancelInvalidAmountAndPartialContribution() {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Meta UI")

        app.buttons["dashboard_guardar_button"].tap()
        app.buttons["Cancelar"].tap()
        XCTAssertTrue(app.staticTexts["Minhas Metas 🎯"].waitForExistence(timeout: 3))

        app.buttons["dashboard_guardar_button"].tap()
        app.buttons["goal_mode_button"].tap()
        XCTAssertTrue(app.navigationBars["Criar Meta"].waitForExistence(timeout: 3))
        tapModalSubmit(in: app)
        XCTAssertTrue(app.navigationBars["Criar Meta"].exists)

        app.textFields["text-origem"].tap()
        app.textFields["text-origem"].typeText("Bicicleta UI")
        app.textFields["textfield-valor"].tap()
        app.textFields["textfield-valor"].typeText("500")
        tapModalSubmit(in: app)
        XCTAssertTrue(app.staticTexts["Bicicleta UI"].waitForExistence(timeout: 5))

        goalButton(named: "Bicicleta UI", in: app).tap()
        XCTAssertTrue(app.staticTexts["0% concluído"].waitForExistence(timeout: 3))
        app.buttons["R$ 25"].tap()
        app.buttons["Confirmar Aporte de R$ 25 🚀"].tap()
        XCTAssertTrue(app.staticTexts["Aporte realizado em 'Bicicleta UI'! 🚀"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testGoalCompletionAndCompletedGoalState() {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Conquista UI")

        app.buttons["dashboard_guardar_button"].tap()
        app.buttons["goal_mode_button"].tap()
        app.textFields["text-origem"].tap()
        app.textFields["text-origem"].typeText("Livro UI")
        app.textFields["textfield-valor"].tap()
        app.textFields["textfield-valor"].typeText("10")
        tapModalSubmit(in: app)

        goalButton(named: "Livro UI", in: app).tap()
        app.buttons["R$ 25"].tap()
        app.buttons["Confirmar Aporte de R$ 25 🚀"].tap()
        XCTAssertTrue(app.staticTexts["Parabéns! Você conquistou 'Livro UI' (+100 XP) 🏆"].waitForExistence(timeout: 5))

        goalButton(named: "Livro UI", in: app).tap()
        XCTAssertTrue(app.staticTexts["Meta Conquistada! Parabéns"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Confirmar Aporte de R$ 10 🚀"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["dashboard_history_button"].tap()
        app.segmentedControls.buttons["Meta Concluída"].tap()
        XCTAssertTrue(app.staticTexts["Cofrinho: Livro UI"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testFamilyRankingDisplaysFamilyMembers() {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Ranking UI")

        app.buttons["dashboard_ranking_button"].tap()
        XCTAssertTrue(app.navigationBars["Ranking Familiar 🏆"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Ranking UI (Você)"].exists)
        XCTAssertTrue(app.staticTexts["Mamãe Clara"].exists)
        XCTAssertTrue(app.staticTexts["Papai Lucas"].exists)
        XCTAssertTrue(app.staticTexts["Irmã Sofia"].exists)
        XCTAssertTrue(app.staticTexts["350 XP"].exists)
    }

    @MainActor
    func testMissionsCanBeCompletedAndReloadedWithoutNetwork() {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Missões UI")

        app.buttons["dashboard_missions_button"].tap()
        XCTAssertTrue(app.navigationBars["Missões Diárias (API)"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Organizar os brinquedos"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Completar"].firstMatch.waitForExistence(timeout: 3))

        app.buttons["Completar"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Resgatada"].waitForExistence(timeout: 5))

        app.buttons["Carregar Novas Missões"].tap()
        XCTAssertTrue(app.staticTexts["Praticar leitura"].waitForExistence(timeout: 5))

        app.buttons["Carregar Novas Missões"].tap()
        XCTAssertTrue(app.staticTexts["Organizar os brinquedos"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Resgatada"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["dashboard_history_button"].tap()
        XCTAssertTrue(app.staticTexts["Missão: Organizar os brinquedos"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testMissionsEmptyState() {
        let app = launchLoggedOutApp(additionalArguments: ["-ui-testing-missions-empty"])
        registerUser(app, name: "Missões vazias UI")

        app.buttons["dashboard_missions_button"].tap()
        XCTAssertTrue(app.staticTexts["Nenhuma missão disponível"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Carregar Novas Missões"].exists)
    }

    @MainActor
    func testMissionsErrorStateCanRetry() {
        let app = launchLoggedOutApp(additionalArguments: ["-ui-testing-missions-error"])
        registerUser(app, name: "Erro de missão UI")

        app.buttons["dashboard_missions_button"].tap()
        XCTAssertTrue(app.staticTexts["Ops! Algo deu errado"].waitForExistence(timeout: 5))
        app.buttons["Tentar Novamente"].tap()
        XCTAssertTrue(app.staticTexts["Buscando missões na API..."].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["Ops! Algo deu errado"].waitForExistence(timeout: 5))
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
    private func launchLoggedOutApp(additionalArguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"] + additionalArguments
        app.launch()

        let logoutButton = app.buttons["dashboard_logout_button"]
        if logoutButton.waitForExistence(timeout: 5) {
            logoutButton.tap()
        }
        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))
        return app
    }

    @MainActor
    private func goalButton(named title: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.containing(.staticText, identifier: title).firstMatch
    }

    @MainActor
    private func tapModalSubmit(in app: XCUIApplication) {
        let submitButton = app.buttons["add_goal_or_deposit_submit_button"]
        if !submitButton.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(submitButton.isHittable)
        submitButton.tap()
    }

    @MainActor
    private func replaceText(in field: XCUIElement, with value: String, in app: XCUIApplication) {
        field.tap()
        field.press(forDuration: 1)
        if app.menuItems["Select All"].waitForExistence(timeout: 2) {
            app.menuItems["Select All"].tap()
        } else {
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 64))
        }
        field.typeText(value)
    }
}
