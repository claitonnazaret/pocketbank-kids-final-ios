import XCTest
@testable import PocketBankKids

final class DomainModelTests: XCTestCase {
    func testUserLevelAndProgressAtLevelBoundaries() {
        let user = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "secret", xp: 0)
        XCTAssertEqual(user.level, 1)
        XCTAssertEqual(user.xpProgressInCurrentLevel, 0)
        XCTAssertEqual(user.evolutionStageName, "Ovo Curioso 🥚")

        user.xp = 99
        XCTAssertEqual(user.level, 1)
        XCTAssertEqual(user.xpProgressInCurrentLevel, 0.99, accuracy: 0.0001)

        user.xp = 100
        XCTAssertEqual(user.level, 2)
        XCTAssertEqual(user.xpProgressInCurrentLevel, 0)
        XCTAssertEqual(user.evolutionStageName, "Filhote Poupador 🐣")

        user.xp = 300
        XCTAssertEqual(user.level, 4)
        XCTAssertEqual(user.evolutionStageName, "Dragão Lendário do Cofre 🐍")
    }

    func testSavingsGoalProgressIsBoundedAndHandlesInvalidTarget() {
        let goal = SavingsGoal(title: "Bicicleta", targetAmount: 200, currentAmount: 50, userEmail: "ana@example.com")
        XCTAssertEqual(goal.progress, 0.25, accuracy: 0.0001)

        goal.currentAmount = 250
        XCTAssertEqual(goal.progress, 1)

        goal.targetAmount = 0
        XCTAssertEqual(goal.progress, 0)
    }

    func testTransactionCategoryFallsBackToDepositForUnknownRawValue() {
        let transaction = TransactionRecord(
            title: "Teste", amount: 10, xpEarned: 20,
            category: .mission, userEmail: "ana@example.com"
        )
        XCTAssertEqual(transaction.category, .mission)

        transaction.categoryRaw = "categoria-desconhecida"
        XCTAssertEqual(transaction.category, .deposit)
    }

    func testMissionDTOMapsAPIKeysAndDefaultsCompletionToFalse() throws {
        let json = #"{"products":[{"id":7,"title":"Arrumar o quarto","description":"Organize os brinquedos","price":12.5,"stock":30}],"total":1}"#.data(using: .utf8)!
        let response = try JSONDecoder().decode(DummyProductsResponse.self, from: json)

        XCTAssertEqual(response.total, 1)
        XCTAssertEqual(response.products.count, 1)
        XCTAssertEqual(response.products[0].id, 7)
        XCTAssertEqual(response.products[0].rewardAmount, 12.5)
        XCTAssertEqual(response.products[0].xpReward, 30)
        XCTAssertFalse(response.products[0].isCompleted)
    }

    func testMissionDTOPreservesCompletionWhenProvided() throws {
        let json = #"{"id":7,"title":"Arrumar o quarto","description":"Organize os brinquedos","price":12.5,"stock":30,"isCompleted":true}"#.data(using: .utf8)!
        let mission = try JSONDecoder().decode(MissionItem.self, from: json)
        XCTAssertTrue(mission.isCompleted)
    }
}
