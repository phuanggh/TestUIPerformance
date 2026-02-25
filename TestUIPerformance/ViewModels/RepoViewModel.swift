//
//  RepoViewModel.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/17.
//

import Combine

// MARK: - DetailState
enum DetailState {
    case idle
    case loading
    case loaded(RepoCommit)
    case error
}

// MARK: - RepoViewModel
@MainActor
final class RepoViewModel {
    let repo: Repo
    var detail: RepoCommit?
    
    var id: Int { repo.id }
    var name: String { repo.name }
    var description: String { (repo.description ?? "").isEmpty ? "N/A" : repo.description! }
    var authorName: String { detail?.authorName ?? "N/A" }
    var date: String { detail?.date ?? "N/A" }
    var message: String { detail?.message ?? "N/A" }
    var sha: String { detail?.sha ?? "N/A" }
    
    init(repo: Repo) {
        self.repo = repo
    }
    
    @Published private(set) var state: DetailState = .idle

    private var task: Task<Void, Never>?

    func loadDetailIfNeeded() {
        guard case .idle = state else { return }

        state = .loading

        task = Task {
            let commit = await APIService.shared.fetchCommits(repoName: repo.name)

            await MainActor.run {
                if let commit = commit {
                    detail = commit
                    state = .loaded(commit)
                } else {
                    state = .error
                }
            }
        }
    }

    func cancelLoading() {
        task?.cancel()
        task = nil
    }
}
