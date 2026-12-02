import XCTest
import SwiftData
@testable import PocketBankKids

private final class StubMissionsAPIService: MissionsAPIServiceProtocol {
    var responses: [DummyProductsResponse] = []
    var error: Error?
    private(set) var requests: [(limit: Int, skip: Int)] = []

    func fetchMissions(limit: Int, skip: Int) async throws -> DummyProductsResponse {
        requests.append((limit, skip))
        if let error { throw error }
        guard !responses.isEmpty else {
            return DummyProductsResponse(products: [], total: 0)
        }
        return responses.removeFirst()
    }
}

@MainActor
final class MissionsViewModelTests: XCTestCase {
    private var container: ModelContainer!
    private var repository: PocketBankRepository!
    private var user: UserAccount!

    override func setUpWithError() throws {
        let schema = Schema([UserAccount.self, SavingsGoal.self, TransactionRecord.self])
        container = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)])
        repository = PocketBankRepository(context: container.mainContext)
        user = UserAccount(name: "Ana", email: "ana@example.com", passwordHash: "pass", completedMissionIds: [2])
        container.mainContext.insert(user)
    }

    func testLoadMissionsMarksPreviouslyCompletedItemsAndSetsSuccess() async {
        let service = StubMissionsAPIService()
        service.responses = [DummyProductsResponse(products: [mission(1), mission(2)], total: 2)]
        let viewModel = MissionsViewModel(user: user, repository: repository, apiService: service)

        await viewModel.loadMissions()

        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.missions.map(\.isCompleted), [false, true])
        if case .success = viewModel.state { } else { XCTFail("O estado deveria ser success.") }
        XCTAssertEqual(service.requests.first?.limit, 5)
        XCTAssertEqual(service.requests.first?.skip, 0)
    }

    func testPaginationAdvancesAndResetsAfterLastPage() async {
        let service = StubMissionsAPIService()
        service.responses = [
            DummyProductsResponse(products: [mission(1)], total: 11),
            DummyProductsResponse(products: [mission(6)], total: 11),
            DummyProductsResponse(products: [mission(11)], total: 11)
        ]
        let viewModel = MissionsViewModel(user: user, repository: repository, apiService: service)

        await viewModel.loadMissions()
        await viewModel.loadMissions()
        await viewModel.loadMissions()

        XCTAssertEqual(service.requests.map(\.skip), [0, 5, 10])
        await viewModel.loadMissions()
        XCTAssertEqual(service.requests.last?.skip, 0)
    }

    func testLoadFailureMovesToErrorState() async {
        let service = StubMissionsAPIService()
        service.error = NSError(domain: "network", code: 1, userInfo: [NSLocalizedDescriptionKey: "offline"])
        let viewModel = MissionsViewModel(user: user, repository: repository, apiService: service)

        await viewModel.loadMissions()

        XCTAssertFalse(viewModel.isLoading)
        if case .error(let message) = viewModel.state {
            XCTAssertEqual(message, "offline")
        } else {
            XCTFail("O estado deveria conter o erro da API.")
        }
    }

    func testRetryAfterLoadFailureUsesSamePageAndShowsMissions() async {
        let service = StubMissionsAPIService()
        service.error = NSError(domain: "network", code: 1)
        let viewModel = MissionsViewModel(user: user, repository: repository, apiService: service)

        await viewModel.loadMissions()
        if case .error = viewModel.state { } else { XCTFail("O estado deveria ser error.") }

        service.error = nil
        service.responses = [DummyProductsResponse(products: [mission(1)], total: 1)]
        await viewModel.loadMissions()

        if case .success = viewModel.state { } else { XCTFail("O estado deveria ser success.") }
        XCTAssertEqual(viewModel.missions.map(\.id), [1])
        XCTAssertEqual(service.requests.map(\.skip), [0, 0])
    }

    func testCompletingMissionUpdatesRepositoryAndViewModel() async {
        let service = StubMissionsAPIService()
        service.responses = [DummyProductsResponse(products: [mission(5)], total: 1)]
        let viewModel = MissionsViewModel(user: user, repository: repository, apiService: service)
        await viewModel.loadMissions()

        viewModel.completeMission(viewModel.missions[0])

        XCTAssertTrue(viewModel.missions[0].isCompleted)
        XCTAssertTrue(user.completedMissionIds.contains(5))
        XCTAssertEqual(repository.fetchTransactions(for: user.email).count, 1)
    }

    private func mission(_ id: Int) -> MissionItem {
        MissionItem(id: id, title: "Missão \(id)", description: "Descrição", rewardAmount: 5, xpReward: 10)
    }
}
