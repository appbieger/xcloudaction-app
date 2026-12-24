import Foundation

// MARK: - GhRepoListOfWorkflowsResponseJSON
struct GhRepoListOfWorkflowsResponseJSON: Codable {
    let totalCount: Int
    let workflows: [GhRepoListOfWorkflowsWorkflow]?

    enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
        case workflows
    }
}

// MARK: - GhRepoListOfWorkflowsWorkflow
struct GhRepoListOfWorkflowsWorkflow: Codable {
    let id: Int
    let nodeID, name, path, state: String?
    let createdAt, updatedAt: String?
    let url: String?
    let htmlURL: String?
    let badgeURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case nodeID = "node_id"
        case name, path, state
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case url
        case htmlURL = "html_url"
        case badgeURL = "badge_url"
    }
}
