import Foundation

enum GitHubError: String, Error ,Hashable,  Codable, LocalizedError {
    case canNotParseResonse
    case rateLimit
    case generalError
    case missingGithHubToken
    case missingGithHubProjectId
    case missingGithHubAccountId
    case missingGithHubWorkflowId
    case missingLoginCred
    case badCredatials
    case offline
    
    var errorDescription: String? {
               switch self {
               case .rateLimit:  return "rateLimit"
               case .canNotParseResonse: return "canNotParseResonse"
               case .generalError: return "generalError"
               case .missingGithHubToken: return "missingGithHubToken"
               case .missingGithHubProjectId: return "missingGithHubProjectId"
               case .missingGithHubAccountId: return "missingGithHubAccountId"
               case .missingGithHubWorkflowId: return "missingGithHubWorkflowId"
               case .missingLoginCred: return "missingLoginCred"
               case .badCredatials: return "badCredatials"
               case .offline: return "offline"
               }
           }

           var recoverySuggestion: String? {
               switch self {
               case .rateLimit:  return "rateLimit"
               case .canNotParseResonse: return "canNotParseResonse"
               case .generalError: return "generalError"
               case .missingGithHubToken: return "missingGithHubToken"
               case .missingGithHubProjectId: return "missingGithHubProjectId"
               case .missingGithHubAccountId: return "missingGithHubAccountId"
               case .missingGithHubWorkflowId: return "missingGithHubWorkflowId"
               case .missingLoginCred: return "missingLoginCred"
               case .badCredatials: return "badCredatials"
               case .offline: return "offline"
               }
           }
}

extension Error {
    /// Returns the instance cast as an `AFError`.
      var asGitHubError: GitHubError? {
        self as? GitHubError
    }
}

struct FetchWorkflowRunResonse {
    var id: String
    var projectId:String
    var name: String
    var htmlUrl:URL
    var brancheName:String?
    var brancheLink:URL?
    var commitSHA:String?
    var commitLink:URL?
    var commitMessage:String?
    var commitActorUserName:String?
    var commitActorUserLink:URL?
    var commitActorUserImageUrl:URL?
    var runStartTimestamp:Date?
    var runEndTimestamp:Date?
    var runNumber:Int?
    var runReason:String?
    var status :String?
    var conclusion :String?
}
