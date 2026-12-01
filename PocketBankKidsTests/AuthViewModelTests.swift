import XCTest
import SwiftData
@testable import PocketBankKids

@MainActor
final class AuthViewModelTests: XCTestCase {
    private let sessionKey = "pocketbank_logged_email"
    private var container: ModelContainer!
    private var repository: PocketBankRepository!

    override func setUpWithError() throws {
        UserDefaults.standard.removeObject(forKey: sessionKey)
        let schema = Schema([UserAccount.self, SavingsGoal.self, TransactionRecord.self])
        container = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)])
        repository = PocketBankRepository(context: container.mainContext)
    }

    override func tearDownWithError() throws {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    func testSubmitRejectsInvalidEmail() {
        let viewModel = AuthViewModel(repository: repository)
        viewModel.email = "sem-email"
        viewModel.password = "senha"

        viewModel.submit()

        XCTAssertEqual(viewModel.errorMessage, "Digite um e-mail válido.")
        XCTAssertFalse(viewModel.isLoading)
    }

    func testSubmitRejectsShortPassword() {
        let viewModel = AuthViewModel(repository: repository)
        viewModel.email = "ana@example.com"
        viewModel.password = "123"

        viewModel.submit()

        XCTAssertEqual(viewModel.errorMessage, "A senha deve ter pelo menos 4 caracteres.")
    }

    func testRegistrationRequiresChildName() {
        let viewModel = AuthViewModel(repository: repository)
        viewModel.isRegisterMode = true
        viewModel.email = "ana@example.com"
        viewModel.password = "1234"
        viewModel.name = "   "

        viewModel.submit()

        XCTAssertEqual(viewModel.errorMessage, "Digite o nome da criança.")
    }

    func testRegistrationCreatesAccountAndPersistsSession() async throws {
        let viewModel = AuthViewModel(repository: repository)
        viewModel.isRegisterMode = true
        viewModel.name = " Ana "
        viewModel.email = " ANA@Example.com "
        viewModel.password = "1234"

        viewModel.submit()
        try await Task.sleep(for: .milliseconds(500))

        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.currentUser?.name, "Ana")
        XCTAssertEqual(viewModel.currentUser?.email, "ana@example.com")
        XCTAssertEqual(UserDefaults.standard.string(forKey: sessionKey), "ana@example.com")
    }

    func testLogoutClearsSessionAndPassword() throws {
        let user = try repository.createUser(name: "Ana", email: "ana@example.com", password: "1234")
        UserDefaults.standard.set(user.email, forKey: sessionKey)
        let viewModel = AuthViewModel(repository: repository)
        viewModel.password = "1234"

        viewModel.logout()

        XCTAssertNil(viewModel.currentUser)
        XCTAssertEqual(viewModel.password, "")
        XCTAssertNil(UserDefaults.standard.string(forKey: sessionKey))
    }
}
