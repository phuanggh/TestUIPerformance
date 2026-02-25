//
//  ServerRepoCommit.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/21.
//

struct ServerRepoCommit: Codable {
    let sha: String
    let commit: ServerRepoCommitDetails
}

struct ServerRepoCommitDetails: Codable {
    let author: ServerRepoCommitAuthor
    let message: String
}

struct ServerRepoCommitAuthor: Codable {
    let name: String
    let date: String
}
