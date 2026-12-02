//
//  MissionsViewModel.swift
//  PocketBankKids
//
//  Created by Nazaret, Claiton Milton Augusto on 26/11/26.
//
import Foundation
import Observation

enum ViewLoadingState {
    case idle
    case loading
    case success
    case error(String)
}

@MainActor
@Observable
final class MissionsViewModel {
    var missions: [MissionItem] = []
    var state: ViewLoadingState = .idle
    
    private let apiService: MissionsAPIServiceProtocol
    private let repository: PocketBankRepositoryProtocol
    private let user: UserAccount
    
    private var currentSkip = 0
    private let limit = 5
    
    init(
        user: UserAccount,
        repository: PocketBankRepositoryProtocol,
        apiService: MissionsAPIServiceProtocol? = nil
    ) {
        self.user = user
        self.repository = repository
        if let apiService {
            self.apiService = apiService
        } else if ProcessInfo.processInfo.arguments.contains("-ui-testing") {
            self.apiService = UITestMissionsAPIService()
        } else {
            self.apiService = MissionsAPIService(session: .shared)
        }
    }
    
    func loadMissions() async {
        state = .loading
        do {
            let response = try await apiService.fetchMissions(limit: limit, skip: currentSkip)
            
            self.missions = response.products.map { item in
                var copy = item
                copy.isCompleted = user.completedMissionIds.contains(item.id)
                return copy
            }
            
            if currentSkip + limit < response.total {
                currentSkip += limit
            } else {
                currentSkip = 0
            }
            
            state = .success
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func completeMission(_ mission: MissionItem) {
        do {
            try repository.completeMission(user: user, mission: mission)
            if let index = missions.firstIndex(where: { $0.id == mission.id }) {
                missions[index].isCompleted = true
            }
        } catch {
            state = .error("Não foi possível salvar a recompensa.")
        }
    }

    var isLoading: Bool {
        if case .loading = state { return true }
        return false
    }
}

private actor UITestMissionsAPIService: MissionsAPIServiceProtocol {
    private var hasFailed = false

    func fetchMissions(limit: Int, skip: Int) async throws -> DummyProductsResponse {
        let arguments = ProcessInfo.processInfo.arguments

        if arguments.contains("-ui-testing-missions-error") && !hasFailed {
            hasFailed = true
            throw URLError(.notConnectedToInternet)
        }

        if arguments.contains("-ui-testing-missions-empty") {
            return DummyProductsResponse(products: [], total: 0)
        }

        let missions = [
            MissionItem(
                id: 900_001,
                title: "Organizar os brinquedos",
                description: "Guarde seus brinquedos depois de brincar.",
                rewardAmount: 10,
                xpReward: 20
            ),
            MissionItem(
                id: 900_002,
                title: "Ajudar em casa",
                description: "Faça uma pequena tarefa para ajudar sua família.",
                rewardAmount: 15,
                xpReward: 30
            ),
            MissionItem(
                id: 900_003,
                title: "Praticar leitura",
                description: "Leia algumas páginas do seu livro favorito.",
                rewardAmount: 8,
                xpReward: 15
            ),
            MissionItem(
                id: 900_004,
                title: "Cuidar das plantas",
                description: "Ajude a regar as plantas da casa.",
                rewardAmount: 12,
                xpReward: 20
            ),
            MissionItem(
                id: 900_005,
                title: "Separar materiais recicláveis",
                description: "Separe os materiais recicláveis corretamente.",
                rewardAmount: 10,
                xpReward: 18
            ),
            MissionItem(
                id: 900_006,
                title: "Planejar uma economia",
                description: "Escolha algo que gostaria de comprar e planeje como poupar.",
                rewardAmount: 20,
                xpReward: 35
            )
        ]
        let page = Array(missions.dropFirst(skip).prefix(limit))
        return DummyProductsResponse(products: page, total: missions.count)
    }
}
