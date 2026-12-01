import XCTest
import SwiftData
@testable import PocketBankKids

@MainActor
final class PocketBankRepositoryTests: XCTestCase {
    private var container: ModelContainer!
    private var repository: PocketBankRepository!

    override func setUpWithError() throws {
        let schema = Schema([UserAccount.self, SavingsGoal.self, TransactionRecord.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [configuration])
        repository = PocketBankRepository(context: container.mainContext)
    }

    override func tearDownWithError() throws {
        repository = nil
        container = nil
    }

    func testCreateUserNormalizesEmailAndCreatesStarterData() throws {
        let user = try repository.createUser(name: "Ana", email: "  ANA@Example.com ", password: "pass")

        XCTAssertEqual(user.email, "ana@example.com")
        XCTAssertEqual(user.balance, 25)
        XCTAssertEqual(user.xp, 50)
        XCTAssertEqual(repository.fetchUser(email: " ANA@example.COM ")?.id, user.id)

        let goals = repository.fetchGoals(for: user.email)
        XCTAssertEqual(goals.count, 1)
        XCTAssertEqual(goals[0].title, "Meu Primeiro Jogo")
        XCTAssertEqual(goals[0].currentAmount, 25)

        let transactions = repository.fetchTransactions(for: user.email)
        XCTAssertEqual(transactions.count, 1)
        XCTAssertEqual(transactions[0].category, .deposit)
        XCTAssertEqual(transactions[0].amount, 25)
        XCTAssertEqual(transactions[0].xpEarned, 50)
    }

    func testGeneralDepositUpdatesBalanceXPAndHistory() throws {
        let user = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "pass")
        container.mainContext.insert(user)

        try repository.addGeneralDeposit(user: user, title: "Mesada", amount: 3)
        XCTAssertEqual(user.balance, 3)
        XCTAssertEqual(user.xp, 10, "Depósitos pequenos devem garantir o mínimo de 10 XP.")

        try repository.addGeneralDeposit(user: user, title: "Presente", amount: 12.5)
        XCTAssertEqual(user.balance, 15.5)
        XCTAssertEqual(user.xp, 35)
        XCTAssertEqual(repository.fetchTransactions(for: user.email).count, 2)
    }

    func testGoalDepositAwardsCompletionRewardOnlyOnce() throws {
        let user = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "pass")
        let goal = SavingsGoal(title: "Bicicleta", targetAmount: 100, currentAmount: 90, userEmail: user.email)
        container.mainContext.insert(user)
        container.mainContext.insert(goal)

        try repository.depositToGoal(user: user, goal: goal, amount: 5)
        XCTAssertFalse(goal.isCompleted)
        XCTAssertEqual(user.xp, 10)
        XCTAssertEqual(repository.fetchTransactions(for: user.email).last?.category, .deposit)

        try repository.depositToGoal(user: user, goal: goal, amount: 5)
        XCTAssertTrue(goal.isCompleted)
        XCTAssertEqual(user.xp, 120)
        XCTAssertEqual(repository.fetchTransactions(for: user.email).first?.category, .goalReward)

        try repository.depositToGoal(user: user, goal: goal, amount: 1)
        XCTAssertEqual(user.xp, 122, "Meta já concluída não deve conceder novamente os 100 XP.")
    }

    func testCompletingSameMissionTwiceDoesNotDuplicateRewardOrTransaction() throws {
        let user = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "pass")
        container.mainContext.insert(user)
        let mission = MissionItem(id: 42, title: "Ler", description: "Leia um livro", rewardAmount: 8, xpReward: 15)

        try repository.completeMission(user: user, mission: mission)
        try repository.completeMission(user: user, mission: mission)

        XCTAssertEqual(user.completedMissionIds, [42])
        XCTAssertEqual(user.balance, 8)
        XCTAssertEqual(user.xp, 15)
        let history = repository.fetchTransactions(for: user.email)
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history[0].category, .mission)
    }

    func testGoalsAndTransactionsAreScopedToUser() throws {
        let first = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "pass")
        let second = UserAccount(name: "Bia", email: "bia@example.com", passwordHash: "pass")
        container.mainContext.insert(first)
        container.mainContext.insert(second)
        try repository.addGoal(SavingsGoal(title: "Livro", targetAmount: 20, userEmail: first.email))
        try repository.addGeneralDeposit(user: second, title: "Mesada", amount: 10)

        XCTAssertEqual(repository.fetchGoals(for: first.email).map(\.title), ["Livro"])
        XCTAssertTrue(repository.fetchGoals(for: second.email).isEmpty)
        XCTAssertTrue(repository.fetchTransactions(for: first.email).isEmpty)
        XCTAssertEqual(repository.fetchTransactions(for: second.email).count, 1)
    }
}
