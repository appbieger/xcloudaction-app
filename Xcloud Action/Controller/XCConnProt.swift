import Foundation

struct MapProjectsStruct: Codable, Hashable {
    let projectId: String?
    let name:String?
    let htmlUrl:URL
    let avatarURL:URL?
}

struct MapWorkflowsStruct {
    let id: String
    let projectId:String?
    let name: String?
    let htmlUrl:URL
}

struct MapAccountInfosStruct {
    let login: String
    let name:String?
    let htmlUrl:URL
    let avatarURL:URL?
}

protocol XCConnProt {
    static func fetchAccountInfos(  token: String?, sessionManager: URLSession ) async throws -> MapAccountInfosStruct
    
    static func fetchProjectInfo(token: String?, projectId: String, sessionManager: URLSession  ) async throws -> MapProjectsStruct?
    
    static func fetchProjectsOfAccount(  token: String?,  sessionManager: URLSession  ) async throws -> [MapProjectsStruct]?
    
    static func fetchWorkflowsOfRepo(token: String?, projectId: String , sessionManager: URLSession  ) async throws -> [MapWorkflowsStruct]?
    
    static func fetchWorkflowRun(token: String?,   projectId: String, workflowId: String , sessionManager: URLSession  ) async throws -> [FetchWorkflowRunResonse]?
    
}
