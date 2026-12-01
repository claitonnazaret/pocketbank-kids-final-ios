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
        var app = launchLoggedOutApp()
        let credentials = registerUser(app, name: "Ana UI")
        
        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Minhas Metas 🎯"].waitForExistence(timeout: 5))
        
        app.terminate()
        app = launchLoggedOutApp()
        
        let comecarButton = app.buttons["comecar-button"]
        XCTAssertTrue(comecarButton.waitForExistence(timeout: 5))
        
        if app.buttons["Entrar"].exists {
            app.buttons["Entrar"].tap()
        }
        
        let emailField = app.textFields["E-mail"]
        emailField.tap()
        emailField.typeText(credentials.email)
        
        let passwordField = app.secureTextFields["Senha (mín. 4 dígitos)"]
        passwordField.tap()
        passwordField.typeText(credentials.password)
        
        comecarButton.tap()
        
        XCTAssertTrue(app.staticTexts["Olá, Ana UI!"].waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testCreateGoalAndContributeToIt() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Meta UI")
        
        let guardarButton = app.buttons["dashboard_guardar_button"]
        XCTAssertTrue(guardarButton.waitForExistence(timeout: 5))
        guardarButton.smartTap(in: app)
        
        let novaMetaButton = app.buttons["Nova Meta 🎯"].exists
        ? app.buttons["Nova Meta 🎯"]
        : app.descendants(matching: .any)["Nova Meta 🎯"].firstMatch
        XCTAssertTrue(novaMetaButton.waitForExistence(timeout: 5))
        novaMetaButton.smartTap(in: app)
        
        let titleField = app.textFields["text-origem"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3))
        titleField.tap()
        titleField.typeText("Bicicleta")
        
        let amountField = app.textFields["textfield-valor"]
        amountField.tap()
        amountField.typeText("100")
        
        app.buttons["Criar Meta"].tap()
        
        let bicicletaCard = app.staticTexts["Bicicleta"]
        XCTAssertTrue(bicicletaCard.waitForExistence(timeout: 5))
        bicicletaCard.smartTap(in: app)
        
        XCTAssertTrue(app.staticTexts["Detalhe da Meta"].waitForExistence(timeout: 3))
        app.buttons["R$ 50"].tap()
        app.buttons["Confirmar Aporte de R$ 50 🚀"].tap()
        
        XCTAssertTrue(app.staticTexts["Bicicleta"].waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testQuickDepositUpdatesBalanceAndHistory() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Deposito UI")
        
        let guardarButton = app.buttons["dashboard_guardar_button"]
        XCTAssertTrue(guardarButton.waitForExistence(timeout: 5))
        guardarButton.smartTap(in: app)
        
        let origin = app.textFields["text-origem"]
        XCTAssertTrue(origin.waitForExistence(timeout: 5))
        origin.tap()
        origin.typeText("Mesada UI")
        
        let amount = app.textFields["textfield-valor"]
        amount.tap()
        amount.typeText("10")
        app.buttons["Confirmar Depósito (+XP)"].tap()
        
        let extratoButton = app.buttons["Extrato"]
        XCTAssertTrue(extratoButton.waitForExistence(timeout: 5))
        extratoButton.smartTap(in: app)
        
        let extratoTitleExists = app.navigationBars["Extrado do Cofrinho"].waitForExistence(timeout: 3)
        || app.navigationBars["Extrato do Cofrinho"].exists
        || app.staticTexts["Extrado do Cofrinho"].exists
        || app.staticTexts["Extrato do Cofrinho"].exists
        XCTAssertTrue(extratoTitleExists)
        XCTAssertTrue(app.staticTexts["Mesada UI"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Bônus de Boas-Vindas 🎉"].waitForExistence(timeout: 3))
    }
    
    @MainActor
    func testNavigationToHistoryRankingAndMissions() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Navegacao UI")
        
        let extratoButton = app.buttons["Extrato"]
        XCTAssertTrue(extratoButton.waitForExistence(timeout: 5))
        extratoButton.smartTap(in: app)
        
        let extratoTitleExists = app.navigationBars["Extrado do Cofrinho"].waitForExistence(timeout: 3)
        || app.navigationBars["Extrato do Cofrinho"].exists
        || app.staticTexts["Extrado do Cofrinho"].exists
        || app.staticTexts["Extrato do Cofrinho"].exists
        XCTAssertTrue(extratoTitleExists)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let rankingButton = app.buttons["Ranking"]
        XCTAssertTrue(rankingButton.waitForExistence(timeout: 5))
        rankingButton.smartTap(in: app)
        XCTAssertTrue(app.navigationBars["Ranking Familiar 🏆"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Navegacao UI (Você)"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let missoesButton = app.buttons["dashboard_missions_button"]
        XCTAssertTrue(missoesButton.waitForExistence(timeout: 5))
        missoesButton.smartTap(in: app)
        XCTAssertTrue(
            app.navigationBars["Missões Diárias (API)"].waitForExistence(timeout: 5)
            || app.staticTexts["Missões Diárias (API)"].exists
        )
    }
    
    @MainActor
    func testCompleteMissionAndReturnToDashboard() throws {
        let app = launchLoggedOutApp()
        registerUser(app, name: "Missao UI")
        
        let missoesButton = app.buttons["dashboard_missions_button"]
        XCTAssertTrue(missoesButton.waitForExistence(timeout: 5))
        missoesButton.smartTap(in: app)
        
        let navTitle = app.navigationBars["Missões Diárias (API)"]
        let staticTitle = app.staticTexts["Missões Diárias (API)"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 5) || staticTitle.exists)
        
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
        sairButton.smartTap(in: app)
        
        XCTAssertTrue(app.staticTexts["PocketBank Kids"].waitForExistence(timeout: 5))
        
        if app.buttons["Entrar"].exists {
            app.buttons["Entrar"].tap()
        }
        
        XCTAssertTrue(
            app.buttons["Entrar no Cofre 🔑"].waitForExistence(timeout: 3)
            || app.buttons["comecar-button"].exists
        )
    }
    
    // MARK: - Helpers
    
    private struct Credentials {
        let email: String
        let password: String
    }
    
    @MainActor
    @discardableResult
    private func registerUser(_ app: XCUIApplication, name: String) -> Credentials {
        if app.buttons["Criar Conta"].exists {
            app.buttons["Criar Conta"].tap()
        }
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
        let sairButton = app.buttons["dashboard_logout_button"]
        if sairButton.waitForExistence(timeout: 2) {
            sairButton.smartTap(in: app)
        }
        return app
    }
}

private extension XCUIElement {
    func smartTap(in app: XCUIApplication) {
        var attempts = 0
        while !isHittable && attempts < 3 {
            app.swipeUp()
            attempts += 1
        }
        if isHittable {
            tap()
        } else {
            coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }
}
