//
//  RepoListViewModel.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/15.
//

import Foundation
import Combine

// MARK: - View State
enum ViewState {
    case idle
    case loading
    case loaded
    case error(Error)
}

// MARK: - Repo List ViewModel
class RepoListViewModel {
    // MARK: - Published Properties
    @Published private(set) var items: [RepoViewModel] = []
    @Published private(set) var state: ViewState = .idle
    
    // MARK: - Private Properties
    private let apiService: APIServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(apiService: APIServiceProtocol = APIService.shared) {
        self.apiService = apiService
    }
    
    // MARK: - Public Methods
    
    /// Loads the initial list of items
    func loadItems() {
        state = .loading
        
        Task { @MainActor in
            do {
                let fetchedItems = try await apiService.fetchRepos()
                
                // Convert to RepoViewModel
                self.items = fetchedItems.map { RepoViewModel(repo: $0) }
                self.state = .loaded
                
            } catch {
                self.state = .error(error)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    /// Returns the number of items
    var numberOfItems: Int {
        return items.count
    }
    
    /// Returns the item at the specified index
    func item(at index: Int) -> RepoViewModel? {
        guard index >= 0 && index < items.count else { return nil }
        return items[index]
    }
}
