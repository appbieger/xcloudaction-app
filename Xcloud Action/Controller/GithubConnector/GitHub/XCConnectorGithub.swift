import Foundation
import SwiftUI
import SwiftData
import AppKit

final class XCConnectorGithub: XCConnProt {

    /// Öffentliche Client-ID der GitHub-OAuth-App. Der Device Flow braucht kein Client-Secret.
    /// Voraussetzung: „Enable Device Flow“ ist in den Einstellungen der OAuth-App aktiviert.
    static let clientID = "6ec592a81f5c40e7057a"
    static let scope = "user,repo,repo:status,repo_deployment,repo:invite,read:user,workflow"

    private struct DeviceCodeResponse: Decodable {
        let device_code: String
        let user_code: String
        let verification_uri: String
        let interval: Int
    }

    private struct TokenResponse: Decodable {
        let access_token: String?
        let error: String?
        let interval: Int?
    }

    /// GitHub Device Flow: https://docs.github.com/apps/oauth-apps/building-oauth-apps/authorizing-oauth-apps#device-flow
    static func getOAuthToken() async throws -> String {
        let code: DeviceCodeResponse = try await postForm("https://github.com/login/device/code",
                                                          ["client_id": clientID, "scope": scope])

        let confirmed = await MainActor.run {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(code.user_code, forType: .string)
            let alert = NSAlert()
            alert.messageText = "Your GitHub code: \(code.user_code)"
            alert.informativeText = "The code has been copied to the clipboard. Paste it on the GitHub page that opens next."
            alert.addButton(withTitle: "Open GitHub")
            alert.addButton(withTitle: "Cancel")
            guard alert.runModal() == .alertFirstButtonReturn,
                  let url = URL(string: code.verification_uri) else { return false }
            NSWorkspace.shared.open(url)
            return true
        }
        guard confirmed else { throw CancellationError() }

        var interval = code.interval
        while true {
            try await Task.sleep(for: .seconds(interval))
            let response: TokenResponse = try await postForm("https://github.com/login/oauth/access_token", [
                "client_id": clientID,
                "device_code": code.device_code,
                "grant_type": "urn:ietf:params:oauth:grant-type:device_code"
            ])
            if let token = response.access_token { return token }
            switch response.error {
            case "authorization_pending": continue
            case "slow_down": interval = response.interval ?? interval + 5
            case "access_denied": throw CancellationError()
            default: throw GitHubError.badCredatials // expired_token u. a.
            }
        }
    }

    private static func postForm<T: Decodable>(_ url: String, _ params: [String: String]) async throws -> T {
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        var form = URLComponents()
        form.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        request.httpBody = form.percentEncodedQuery?.data(using: .utf8)
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }

    static func projectnameOutOfURL(url: URL  ) -> String? {
            url.gitHubProjectName()
    }
 
    static func fetchAccountInfos(  token: String?, sessionManager: URLSession = .shared) async throws -> MapAccountInfosStruct {
        if token == XConnectorDemo.token { return try await XConnectorDemo.fetchAccountInfos(token: token, sessionManager: sessionManager) }
     //   guard token != "" else {   throw  GitHubError.missingGithHubToken  }
     //   guard let token = token else {   throw  GitHubError.missingGithHubToken  }

        let value: GhUserResponseJson? = try await get(GhUserResponseJson.self, "https://api.github.com/user", token: token, session: sessionManager)

                // "login": "octocat",
                // "name": "monalisa octocat",
                // "html_url": "https://github.com/octocat",
                // "avatar_url": "https://github.com/images/error/octocat_happy.gif",

                let retArray = MapAccountInfosStruct(login: value?.login ?? "noLogin" ,
                                                     name: value?.name   ,
                                                     htmlUrl: URL(string: value?.htmlURL  ) ?? URL.gitHubURL(),
                                avatarURL: URL(string: value?.avatarURL  ))
        return retArray
    }

    static func fetchProjectInfoUrl(projectId: String  ) -> String {
        "https://api.github.com/repos/\(projectId)"
    }

    static func fetchProjectInfo(token: String?, projectId: String, sessionManager: URLSession = .shared) async throws ->
    MapProjectsStruct? {
        if token == XConnectorDemo.token { return try await XConnectorDemo.fetchProjectInfo(token: token, projectId: projectId, sessionManager: sessionManager) }
      guard token != "" else {   throw  GitHubError.missingGithHubToken  }
       guard let token = token else {   throw  GitHubError.missingGithHubToken  }
        guard   projectId != "" else {   throw  GitHubError.missingGithHubProjectId }

        let value: GhRepoListOfUserResponseJSONElement? = try await get(GhRepoListOfUserResponseJSONElement.self, fetchProjectInfoUrl(projectId: projectId), token: token, session: sessionManager)

                // "name": "appbieger.com",
                // "full_name": "appbieger/appbieger.com",
                // "html_url": "https://github.com/appbieger/appbieger.com",
                // "owner": { "avatar_url": "https://avatars.githubusercontent.com/u/5268767?v=4",

                let retArray =   MapProjectsStruct(projectId: value?.fullName,
                                                   name: value?.name,
                                                   htmlUrl:URL(string: value?.htmlURL) ?? .gitHubURL(),
                                                   avatarURL: URL(string: value?.owner?.avatarURL))
        return retArray
    }

    static func fetchProjectsOfAccount(  token: String?,  sessionManager: URLSession = .shared) async throws ->
    [MapProjectsStruct]? {
        if token == XConnectorDemo.token { return try await XConnectorDemo.fetchProjectsOfAccount(token: token, sessionManager: sessionManager) }
     //   guard token != "" else {   throw  GitHubError.missingGithHubToken  }
        guard let token = token else {   throw  GitHubError.missingGithHubToken  }

        // GitHub liefert höchstens 100 Repos pro Seite (ohne `per_page` nur 30), deshalb alle Seiten laden.
        let pageSize = 100
        var value: [GhRepoListOfUserResponseJSONElement] = []
        var page = 1
        while true {
            let repos = try await get([GhRepoListOfUserResponseJSONElement].self, "https://api.github.com/user/repos?per_page=\(pageSize)&page=\(page)", token: token, session: sessionManager)
            value += repos
            if repos.count < pageSize { break }
            page += 1
        }

                // "name": "appbieger.com",
                // "full_name": "appbieger/appbieger.com",
                // "html_url": "https://github.com/appbieger/appbieger.com",
                // "owner": { "avatar_url": "https://avatars.githubusercontent.com/u/5268767?v=4",

                let retArray = value.map {
                    MapProjectsStruct(projectId: $0.fullName,
                                      name: $0.name,
                                      htmlUrl:URL(string: $0.htmlURL) ?? .gitHubURL(),
                                      avatarURL: URL(string: $0.owner?.avatarURL))
                }
        return retArray
    }

    static func fetchWorkflowsOfRepoUrl(projectId: String) -> String {
        "https://api.github.com/repos/\(projectId)/actions/workflows"
    }

    static func fetchWorkflowsOfRepo(token: String?, projectId: String , sessionManager: URLSession = .shared) async throws -> [MapWorkflowsStruct]? {
        if token == XConnectorDemo.token { return try await XConnectorDemo.fetchWorkflowsOfRepo(token: token, projectId: projectId, sessionManager: sessionManager) }
        guard token != "" else {   throw  GitHubError.missingGithHubToken  }
        guard let token = token else {   throw  GitHubError.missingGithHubToken  } 
        guard   projectId != "" else {   throw  GitHubError.missingGithHubProjectId }

        let value: GhRepoListOfWorkflowsResponseJSON? = try await get(GhRepoListOfWorkflowsResponseJSON.self, fetchWorkflowsOfRepoUrl( projectId: projectId), token: token, session: sessionManager)

                // "id": 38840855,
                // "name": "Build Android",
                //   "html_url": "https://github.com/appbieger/jocono-app/blob/main/.github/workflows/android.yml",

                let retArray = value?.workflows?.map {
                    MapWorkflowsStruct(id:    String("\($0.id)"),
                     projectId: projectId,
                     name: $0.name  ,
                                       htmlUrl:URL(string: $0.htmlURL ?? "")?.workflowURLByPassingPath(path: $0.path ?? "") ?? URL.gitHubURL() )  
                }
        return retArray
    }

    static func fetchWorkflowRunUrl(projectId: String, workflowId: String ) -> String {
        "https://api.github.com/repos/\(projectId)/actions/workflows/\(workflowId)/runs?exclude_pull_requests=true"

    }

    static func fetchWorkflowRun(token: String?,   projectId: String, workflowId: String , sessionManager: URLSession = .shared) async throws -> [FetchWorkflowRunResonse]? {
        if token == XConnectorDemo.token { return try await XConnectorDemo.fetchWorkflowRun(token: token, projectId: projectId, workflowId: workflowId, sessionManager: sessionManager) }
   //     guard token != "" else {   throw  GitHubError.missingGithHubToken  }
   //     guard let token = token else {   throw  GitHubError.missingGithHubToken  }
        guard   projectId != "" else {   throw  GitHubError.missingGithHubProjectId }
        guard   workflowId != "" else {   throw  GitHubError.missingGithHubWorkflowId }
          
            // https://api.github.com/repos/appbieger/hundeschule-meisterhund.de/actions/workflows/12273146/runs
        let value: GhRepoWorkflowRunsResponseJSON? = try await get(GhRepoWorkflowRunsResponseJSON.self, fetchWorkflowRunUrl(projectId: projectId, workflowId: workflowId), token: token, session: sessionManager)

                //  print (String(data: response.data!, encoding: .utf8) ?? "" )

                let retArray  = value?.workflowRuns?.map {

                    let startTime = Date.fromGitHUBDateString($0.runStartedAt)
                    let endTime = ($0.conclusion == nil)  ?   nil :  Date.fromGitHUBDateString($0.updatedAt)

                    //  "id": 4246396370,
                    //  "name": ".github/workflows/build.yml",
                    //  "html_url": "https://github.com/Jocono-App/jocono-app/actions/runs/4246396370",
                    //  "head_branch": "main",
                    //  "branches_url": "https://api.github.com/repos/Jocono-App/jocono-app/branches{/branch}",
                    //  "head_sha": "f9eba2f1a77f938d434dc7bdccf75c842beb1e04",
                    //   "head_repository": {   "branches_url": "https://api.github.com/repos/Jocono-App/jocono-app/branches{/branch}",

                    let ret = FetchWorkflowRunResonse(id: String("\($0.id ?? 0)"),
                                                      projectId: projectId,
                                                      name:  $0.displayTitle ?? ""  ,
                                                      htmlUrl:URL(string: $0.htmlURL)?.workflowURLByPassingPath(path: $0.path ?? "" ) ??  URL.gitHubURL() ,
                                                      brancheName:   $0.headBranch   ,
                                                      brancheLink:  URL(string: $0.headRepository?.branchesURL  )  ,
                                                      commitSHA:$0.headSHA,
                                                      commitLink:  URL(string: $0.headRepository?.commitsURL  ),
                                                      commitMessage: $0.headCommit?.message  ,
                                                      commitActorUserName:$0.triggeringActor?.login,
                                                      commitActorUserLink: URL(string: $0.triggeringActor?.htmlURL  ),
                                                      commitActorUserImageUrl: URL(string: $0.triggeringActor?.avatarURL  )  ,
                                                      runStartTimestamp:startTime,
                                                      runEndTimestamp: endTime,
                                                      runNumber: $0.runNumber,
                                                      runReason: $0.displayTitle,
                                                      status: $0.status,
                                                      conclusion: $0.conclusion)
                    return ret
                }
        return retArray
    }

    static func processSpecialError(data: Data?) -> GitHubError? {
        if let data = data {
            if let str = String(data: data, encoding: .utf8 ) {
                if str.contains("API rate limit exceeded for user ID") {
                    return GitHubError.rateLimit
                }
                if str.contains("Bad credentials") {
                    return GitHubError.badCredatials
                }
            }
        }
        return nil
    }

    static func requestHeader(_ token: String?) -> [String: String] {
        var headers = ["Accept": "application/vnd.github+json", "X-GitHub-Api-Version": "2022-11-28"]
        if let token { headers["Authorization"] = "Bearer \(token)" }
        return headers
    }

    /// GET mit JSON-Decoding. Wie früher mit Alamofire: Antwort lässt sich nicht decodieren
    /// → Ratelimit / Bad credentials werden zu `GitHubError`, sonst der Decoding-Fehler.
    static func get<T: Decodable>(_ type: T.Type, _ url: String, token: String?, session: URLSession) async throws -> T {
        guard let url = URL(string: url) else { throw GitHubError.generalError }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = requestHeader(token)
        let (data, _) = try await session.data(for: request)
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw processSpecialError(data: data) ?? error
        }
    }

}

extension Thread {
    var threadName: String {
        if isMainThread {
            return "main"
        } else if let threadName = Thread.current.name, !threadName.isEmpty {
            return threadName
        } else {
            return description
        }
    }
    
    var queueName: String {
        if let queueName = String(validatingUTF8: __dispatch_queue_get_label(nil)) {
            return queueName
        } else if let operationQueueName = OperationQueue.current?.name, !operationQueueName.isEmpty {
            return operationQueueName
        } else if let dispatchQueueName = OperationQueue.current?.underlyingQueue?.label, !dispatchQueueName.isEmpty {
            return dispatchQueueName
        } else {
            return "n/a"
        }
    }
}
