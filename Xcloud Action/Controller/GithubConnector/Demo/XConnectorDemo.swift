import Foundation

/// Offline demo data. An account whose token is `XConnectorDemo.token` never talks to GitHub:
/// `XCConnectorGithub` answers its requests from here. Used by App Review, "Try Demo" and tests.
final class XConnectorDemo: XCConnProt {
    static let token = "xcloudaction-demo"
    static let projectIds = ["xcloud-demo/mac-app", "xcloud-demo/website", "xcloud-demo/api-server"]

    static var deepLink: URL {
        let urls = projectIds.map { "\"https://github.com/\($0)\"" }.joined(separator: ",")
        var comps = URLComponents(string: "xcloudaction://addaccount")!
        comps.queryItems = [URLQueryItem(name: "type", value: "github"),
                            URLQueryItem(name: "token", value: token),
                            URLQueryItem(name: "serverid", value: "xcloud-demo"),
                            URLQueryItem(name: "projectUrls", value: "[\(urls)]")]
        return comps.url!
    }

    private static let workflowNames = [
        "xcloud-demo/mac-app": ["Build and test", "SwiftLint", "Release", "Nightly UI tests"],
        "xcloud-demo/website": ["Deploy to Pages", "Link check"],
        "xcloud-demo/api-server": ["CI", "Docker image", "Integration tests", "CodeQL", "Dependabot updates"]
    ]
    private static let branches = ["main", "main", "feature/menu-bar", "bugfix/login-timeout", "design/dark-mode", "main"]
    private static let messages = ["Fix crash on wake from sleep", "Update dependencies", "Add menu bar status icon",
                                   "Improve error messages", "Refactor run list sorting", "Bump version to 2.4.1",
                                   "Speed up workflow fetching", "Polish dark mode colors"]
    private static let actors = ["mona", "octocat", "hubot", "ada"]

    private static func url(_ path: String) -> URL { URL(string: "https://github.com/\(path)")! }

    static func fetchAccountInfos(token: String?, sessionManager: URLSession) async throws -> MapAccountInfosStruct {
        MapAccountInfosStruct(login: "xcloud-demo", name: "Demo Account", htmlUrl: url("xcloud-demo"), avatarURL: nil)
    }

    static func fetchProjectInfo(token: String?, projectId: String, sessionManager: URLSession) async throws -> MapProjectsStruct? {
        MapProjectsStruct(projectId: projectId, name: projectId.components(separatedBy: "/").last, htmlUrl: url(projectId), avatarURL: nil)
    }

    static func fetchProjectsOfAccount(token: String?, sessionManager: URLSession) async throws -> [MapProjectsStruct]? {
        var projects: [MapProjectsStruct] = []
        for id in projectIds {
            if let project = try await fetchProjectInfo(token: token, projectId: id, sessionManager: sessionManager) {
                projects.append(project)
            }
        }
        return projects
    }

    static func fetchWorkflowsOfRepo(token: String?, projectId: String, sessionManager: URLSession) async throws -> [MapWorkflowsStruct]? {
        (workflowNames[projectId] ?? ["CI"]).enumerated().map { index, name in
            MapWorkflowsStruct(id: "\(projectId)#\(index)", projectId: projectId, name: name,
                               htmlUrl: url("\(projectId)/actions"))
        }
    }

    static func fetchWorkflowRun(token: String?, projectId: String, workflowId: String,
                                 sessionManager: URLSession) async throws -> [FetchWorkflowRunResonse]? {
        // Stable per workflow, so a refresh doesn't shuffle the list. Dates are relative to now.
        let seed = abs(workflowId.unicodeScalars.reduce(7) { $0 &* 31 &+ Int($1.value) })
        let now = Date.now
        return (0..<12).map { index in
            let pick = (seed / 3 + index * 7) % 97
            let number = 1200 - index - seed % 50
            let start = now.addingTimeInterval(-Double(index) * 5400 - Double(seed % 1800) - 300)
            let running = index == 0 && seed % 3 == 0
            let failed = !running && pick % 6 == 0
            let actor = actors[pick % actors.count]
            let branch = branches[pick % branches.count]
            return FetchWorkflowRunResonse(
                id: "\(workflowId)-\(number)",
                projectId: projectId,
                name: messages[pick % messages.count],
                htmlUrl: url("\(projectId)/actions/runs/\(number)"),
                brancheName: branch,
                brancheLink: url("\(projectId)/tree/\(branch)"),
                commitSHA: String(format: "%07x", seed &* (index + 3) % 0xFFFFFFF),
                commitLink: url("\(projectId)/commits"),
                commitMessage: messages[pick % messages.count],
                commitActorUserName: actor,
                commitActorUserLink: url(actor),
                commitActorUserImageUrl: nil,
                runStartTimestamp: start,
                runEndTimestamp: running ? nil : start.addingTimeInterval(Double(60 + pick * 23)),
                runNumber: number,
                runReason: index % 4 == 0 ? "pull_request" : "push",
                status: running ? "in_progress" : "completed",
                conclusion: running ? "" : (failed ? "failure" : "success"))
        }
    }
}
