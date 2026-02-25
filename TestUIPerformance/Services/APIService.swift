//
//  APIService.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/15.
//

import Foundation

// MARK: - API Service Protocol
protocol APIServiceProtocol {
    func fetchRepos() async throws -> [Repo]
}

// MARK: - API Service Implementation
final class APIService: APIServiceProtocol {
    
    static let shared = APIService()
    
    private let baseURL = "https://api.github.com"
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetchRepos() async throws -> [Repo] {
        return Repo.mockData
        
        let urlString = "\(baseURL)/users/mralexgray/repos"
        
        do {
            let repos = try await fetchData(urlString: urlString, type: ServerRepo.self)
            return repos?.map { repo in
                Repo(id: repo.id, name: repo.name, description: repo.description)
            } ?? []
        } catch {
            throw error
        }
        
//        guard let url = URL(string: urlString) else {
//            throw APIError.invalidURL
//        }
//        
//        do {
//            let (data, response) = try await session.data(from: url)
//            
//            guard let httpResponse = response as? HTTPURLResponse else {
//                throw APIError.invalidResponse
//            }
//            
//            guard (200...299).contains(httpResponse.statusCode) else {
//                throw APIError.serverError(statusCode: httpResponse.statusCode)
//            }
//            
//            let decoder = JSONDecoder()
//            let repos = try decoder.decode([ServerRepo].self, from: data)
//            
//            return repos.map { repo in
//                Repo(id: repo.id, name: repo.name, description: repo.description)
//            }
//            
//        } catch let error as APIError {
//            throw error
//        } catch let error as DecodingError {
//            throw APIError.decodingError(error)
//        } catch {
//            throw APIError.networkError(error)
//        }
    }
    
    func fetchCommits(repoName: String) async -> RepoCommit? {
        try? await Task.sleep(nanoseconds: 300_000_000)
        let commits = [RepoCommit.mockData, RepoCommit.mockDataShort, RepoCommit.mockDataLong, RepoCommit.mockDataNoMessage]
        return commits.randomElement()
        
        let urlString = "\(baseURL)/repos/mralexgray/\(repoName)/commits"

        do {
            let commits = try await fetchData(urlString: urlString, type: ServerRepoCommit.self)
            guard let firstCommit = commits?.first else {
                return nil
            }
            return RepoCommit(
                sha: firstCommit.sha,
                authorName: firstCommit.commit.author.name,
                date: firstCommit.commit.author.date,
                message: firstCommit.commit.message
            )
        } catch {
            return nil
        }
        
//        guard let url = URL(string: urlString) else {
//            return nil
//        }
//        
//        do {
//            let (data, response) = try await session.data(from: url)
//            
//            guard let httpResponse = response as? HTTPURLResponse,
//                  (200...299).contains(httpResponse.statusCode) else {
//                return nil
//            }
//            
//            let decoder = JSONDecoder()
//            let commits = try decoder.decode([ServerRepoCommit].self, from: data)
//            
//            guard let firstCommit = commits.first else {
//                return nil
//            }
//            
//            return RepoCommit(
//                sha: firstCommit.sha,
//                authorName: firstCommit.commit.author.name,
//                date: firstCommit.commit.author.date,
//                message: firstCommit.commit.message
//            )
//        } catch {
//            return nil
//        }
    }
    
    func fetchData<T:Decodable>(urlString: String, type: T.Type) async throws -> [T]? {
        guard let url = URL(string: urlString) else {
            return nil
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                return nil
            }
            
            let decoder = JSONDecoder()
            let commits = try decoder.decode([T].self, from: data)
            
            return commits
        } catch {
            throw error
        }
    }
}
