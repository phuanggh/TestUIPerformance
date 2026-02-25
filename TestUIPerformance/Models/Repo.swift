//
//  Item.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/15.
//

import Foundation

// MARK: - Repo Model
struct Repo: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
    }
}



// MARK: mock data
extension Repo {
    static var mockData: [Repo] {
        return [
            Repo(id: 1, name: "Repo One", description: ""),
            Repo(id: 2, name: "Repo Two", description: "This is the second repository."),
            Repo(id: 3, name: "Repo Three Repo Three", description: "This is the third repository. This is the third repository. This is the third repository. This is the third repository"),
            Repo(id: 4, name: "Repo Four", description: nil),
            Repo(id: 5, name: "Repo Five Repo Five", description: "Fifth repo description."),
            Repo(id: 6, name: "Repo Six", description: "This is the sixth repository."),
            Repo(id: 7, name: "Repo Seven", description: nil),
            Repo(id: 8, name: "Repo Eight Repo Eight", description: "Eighth repo description."),
            Repo(id: 9, name: "Repo Nine", description: "This is the ninth repository."),
            Repo(id: 10, name: "Repo Ten", description: nil),
            Repo(id: 11, name: "Repo Eleven Repo Eleven", description: "Eleventh repo description."),
            Repo(id: 12, name: "Repo Twelve", description: "This is the twelfth repository."),
            Repo(id: 13, name: "Repo Thirteen", description: "Long long long description long long long description long long long description long long long description."),
            Repo(id: 14, name: "Repo Fourteen Repo Fourteen", description: "Fourteenth repo description."),
            Repo(id: 15, name: "Repo Fifteen", description: nil),
            Repo(id: 16, name: "Repo Sixteen", description: "This is the sixteenth repository."),
            Repo(id: 17, name: "Repo Seventeen Repo Seventeen", description: "Seventeenth repo description."),
            Repo(id: 18, name: "Repo Eighteen", description: "This is the eighteenth repository."),
            Repo(id: 19, name: "Repo Nineteen", description: nil),
            Repo(id: 20, name: "Repo Twenty Repo Twenty", description: "Twentieth repo description."),
            Repo(id: 21, name: "Repo Twenty-One", description: "This is the twenty-first repository."),
            Repo(id: 22, name: "Repo Twenty-Two", description: nil),
            Repo(id: 23, name: "Repo Twenty-Three Repo Twenty-Three", description: "Twenty-third repo description."),
            Repo(id: 24, name: "Repo Twenty-Four", description: "This is the twenty-fourth repository."),
            Repo(id: 25, name: "Repo Twenty-Five", description: "Fifth repo description."),
            Repo(id: 26, name: "Repo Twenty-Six", description: nil),
            Repo(id: 27, name: "Repo Twenty-Seven Repo Twenty-Seven", description: "Twenty-seventh repo description."),
            Repo(id: 28, name: "Repo Twenty-Eight", description: "This is the twenty-eighth repository."),
            Repo(id: 29, name: "Repo Twenty-Nine", description: nil),
            Repo(id: 30, name: "Repo Thirty Repo Thirty", description: "Thirtieth repo description."),
            Repo(id: 31, name: "Repo Thirty-One", description: "This is the thirty-first repository."),
            Repo(id: 32, name: "Repo Thirty-Two", description: nil)
        ]
    }
}
