import XCTest
import SwiftData
@testable import PocketBankKids

@MainActor
final class DashboardViewModelTests: XCTestCase {
    private var container: ModelContainer!
    private var repository: PocketBankRepository!
    private var user: UserAccount!

    override func setUpWithError() throws {
        let schema = Schema([UserAccount.self, SavingsGoal.self, TransactionRecord.self])
        container = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)])
        repository = PocketBankRepository(context: container.mainContext)
        user = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "pass")
        container.mainContext.insert(user)
    }

    func testInitializationLoadsGoalsAndTransactions() throws {
        try repository.addGoal(SavingsGoal(title: "Livro", targetAmount: 30, userEmail: user.email))
        try repository.addGeneralDeposit(user: user, title: "Mesada", amount: 5)

        let viewModel = DashboardViewModel(user: user, repository: repository)
        XCTAssertEqual(viewModel.goals.count, 1)
        XCTAssertEqual(viewModel.transactions.count, 1)
    }

    func testTransactionFilterReturnsOnlySelectedCategoryAndCanReset() throws {
        try repository.addGeneralDeposit(user: user, title: "Mesada", amount: 5)
        try repository.completeMission(user: user, mission: MissionItem(id: 1, title: "Ler", description: "Ler", rewardAmount: 2, xpReward: 3))
        let viewModel = DashboardViewModel(user: user, repository: repository)

        viewModel.selectedFilter = .mission
        XCTAssertEqual(viewModel.filteredTransactions.count, 1)
        XCTAssertEqual(viewModel.filteredTransactions[0].category, .mission)

        viewModel.selectedFilter = nil
        XCTAssertEqual(viewModel.filteredTransactions.count, 2)
    }

    func testCreateGoalAndQuickDepositRefreshDashboardAndShowFeedback() {
        let viewModel = DashboardViewModel(user: user, repository: repository)
        viewModel.createGoal(title: "Skate", targetAmount: 80, icon: "figure.skating")
        XCTAssertEqual(viewModel.goals.map(\.title), ["Skate"])
        XCTAssertEqual(viewModel.feedbackBanner, "Nova meta 'Skate' criada! 🎯")

        viewModel.makeQuickDeposit(title: "Mesada", amount: 10)
        XCTAssertEqual(user.balance, 10)
        XCTAssertEqual(viewModel.transactions.count, 1)
        XCTAssertNotNil(viewModel.feedbackBanner)
    }

    func testContributingEnoughCompletesGoalAndShowsRewardMessage() throws {
        let goal = SavingsGoal(title: "Jogo", targetAmount: 10, currentAmount: 5, userEmail: user.email)
        try repository.addGoal(goal)
        let viewModel = DashboardViewModel(user: user, repository: repository)

        viewModel.contributeToGoal(goal, amount: 5)

        XCTAssertTrue(goal.isCompleted)
        XCTAssertTrue(viewModel.feedbackBanner?.contains("conquistou 'Jogo'") == true)
    }
}
