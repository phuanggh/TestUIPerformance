//
//  RepoCommit.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/21.
//

// MARK: - RepoCommit Model
struct RepoCommit: Codable {
    let sha: String
    let authorName: String
    let date: String
    let message: String
}

extension RepoCommit {
    static var mockData: RepoCommit {
        return RepoCommit(sha: "abc123abc123abc123abc123abc123", authorName: "John Doe", date: "2026-01-15T12:34:56Z", message: "Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit")
    }
    static var mockDataShort: RepoCommit {
        return RepoCommit(sha: "abc123", authorName: "Jane Smith", date: "2026-01-14T11:22:33Z", message: "Fix bug")
    }
    
    static var mockDataNoMessage: RepoCommit {
        return RepoCommit(sha: "def456def456def456def456def456", authorName: "Alice Johnson", date: "2026-01-13T10:20:30Z", message: "")
    }
    
    static var mockDataLong: RepoCommit {
        return RepoCommit(sha: "abc123abc123abc123abc123abc123", authorName: "John Doe", date: "2026-01-15T12:34:56Z", message: "Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit Initial commit")
    }
}
