// swiftlint:disable file_length
import Foundation

// MARK: - GhRepoWorkflowRunsResponseJSON
struct GhRepoWorkflowRunsResponseJSON: Codable {
    let totalCount: Int
    let workflowRuns: [GhRepoWorkflowRunsWorkflowRun]?
    let message : String?
    let documentationUrl : String?

    enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
        case workflowRuns = "workflow_runs"
        case message = "message"
        case documentationUrl = "documentation_url"
    }
}

// MARK: - GhRepoWorkflowRunsWorkflowRun
struct GhRepoWorkflowRunsWorkflowRun: Codable {
    let id: Int?
    let name, nodeID, headBranch, headSHA: String?
    let path, displayTitle: String?
    let runNumber: Int?
    let event, status, conclusion: String?
    let workflowID, checkSuiteID: Int?
    let checkSuiteNodeID: String?
    let url, htmlURL: String?
  //  let pullRequests: [JSONAny]?
    let createdAt, updatedAt: String?
 //   let actor: GhRepoWorkflowRunsActor?
    let runAttempt: Int?
  //  let referencedWorkflows: [JSONAny]?
    let runStartedAt: String?
    let triggeringActor: GhRepoWorkflowRunsActor?
    let jobsURL, logsURL, checkSuiteURL, artifactsURL: String?
    let cancelURL, rerunURL: String?
    let previousAttemptURL: String?
    let workflowURL: String?
    let headCommit: GhRepoWorkflowRunsHeadCommit?
      let   headRepository: GhRepoWorkflowRunsRepository?
      let repository: GhRepoWorkflowRunsRepository?

    enum CodingKeys: String, CodingKey {
        case id, name
        case nodeID = "node_id"
        case headBranch = "head_branch"
        case headSHA = "head_sha"
        case path
        case displayTitle = "display_title"
        case runNumber = "run_number"
        case event, status, conclusion
        case workflowID = "workflow_id"
        case checkSuiteID = "check_suite_id"
        case checkSuiteNodeID = "check_suite_node_id"
        case url
        case htmlURL = "html_url"
      //  case pullRequests = "pull_requests"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
   //     case actor
        case runAttempt = "run_attempt"
      //  case referencedWorkflows = "referenced_workflows"
        case runStartedAt = "run_started_at"
        case triggeringActor = "triggering_actor"
        case jobsURL = "jobs_url"
        case logsURL = "logs_url"
        case checkSuiteURL = "check_suite_url"
        case artifactsURL = "artifacts_url"
        case cancelURL = "cancel_url"
        case rerunURL = "rerun_url"
        case previousAttemptURL = "previous_attempt_url"
        case workflowURL = "workflow_url"
        case headCommit = "head_commit"
     case repository
        case headRepository = "head_repository"
    }
}

// MARK: - GhRepoWorkflowRunsActor
struct GhRepoWorkflowRunsActor: Codable {
    let login: String?
    let id: Int?
  //  let nodeID: GhRepoWorkflowRunsNodeID?
    let avatarURL: String?
 //   let gravatarID: String?
    let url, htmlURL, followersURL: String?
    //  let url, htmlURL, followersURL: String?
    //  let url, htmlURL, followersURL: String?
//    let followingURL: GhRepoWorkflowRunsFollowingURL?
  //  let gistsURL: GhRepoWorkflowRunsGistsURL?
  //  let starredURL: GhRepoWorkflowRunsStarredURL?
    //   let subscriptionsURL, organizationsURL, reposURL: String?
 //   let eventsURL: GhRepoWorkflowRunsEventsURL?
  //  let receivedEventsURL: String?
  //  let type: GhRepoWorkflowRunsType?
   // let siteAdmin: Bool?

    enum CodingKeys: String, CodingKey {
      //  case login, id
        case   id
        case   login
        // case nodeID = "node_id"
        case avatarURL = "avatar_url"
    //    case gravatarID = "gravatar_id"
        case url
        case htmlURL = "html_url"
        case followersURL = "followers_url"
       // case followingURL = "following_url"
    //    case gistsURL = "gists_url"
   //     case starredURL = "starred_url"
   //     case subscriptionsURL = "subscriptions_url"
    //    case organizationsURL = "organizations_url"
    //    case reposURL = "repos_url"
  //      case eventsURL = "events_url"
    //    case receivedEventsURL = "received_events_url"
   //     case type
        // case siteAdmin = "site_admin"
    }

}

// MARK: - GhRepoWorkflowRunsHeadCommit
struct GhRepoWorkflowRunsHeadCommit: Codable {
    let id, treeID, message: String?
    let timestamp: String?
    let author, committer: GhRepoWorkflowRunsAuthor?

    enum CodingKeys: String, CodingKey {
        case id
        case treeID = "tree_id"
        case message, timestamp, author, committer
    }
}

// MARK: - GhRepoWorkflowRunsAuthor
struct GhRepoWorkflowRunsAuthor: Codable {
    let name, email: String?
}

// MARK: - GhRepoWorkflowRunsRepository
struct GhRepoWorkflowRunsRepository: Codable {
    let id: Int?
    let nodeID, name, fullName: String?
    let repositoryPrivate: Bool?
   let owner: GhRepoWorkflowRunsActor?
    let htmlURL: String?
    let description: String?
    let fork: Bool?
    let url, forksURL: String?
    let keysURL, collaboratorsURL: String?
    let teamsURL, hooksURL: String?
    let issueEventsURL: String?
    let eventsURL: String?
    let assigneesURL, branchesURL: String?
    let tagsURL: String?
    let blobsURL, gitTagsURL, gitRefsURL, treesURL: String?
    let statusesURL: String?
    let languagesURL, stargazersURL, contributorsURL, subscribersURL: String?
    let subscriptionURL: String?
    let commitsURL, gitCommitsURL, commentsURL, issueCommentURL: String?
    let contentsURL, compareURL: String?
    let mergesURL: String?
    let archiveURL: String?
    let downloadsURL: String?
    let issuesURL, pullsURL, milestonesURL, notificationsURL: String?
    let labelsURL, releasesURL: String?
    let deploymentsURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case nodeID = "node_id"
        case name
        case fullName = "full_name"
        case repositoryPrivate = "private"
        case owner
        case htmlURL = "html_url"
        case description, fork, url
        case forksURL = "forks_url"
        case keysURL = "keys_url"
        case collaboratorsURL = "collaborators_url"
        case teamsURL = "teams_url"
        case hooksURL = "hooks_url"
        case issueEventsURL = "issue_events_url"
        case eventsURL = "events_url"
        case assigneesURL = "assignees_url"
        case branchesURL = "branches_url"
        case tagsURL = "tags_url"
        case blobsURL = "blobs_url"
        case gitTagsURL = "git_tags_url"
        case gitRefsURL = "git_refs_url"
        case treesURL = "trees_url"
        case statusesURL = "statuses_url"
        case languagesURL = "languages_url"
        case stargazersURL = "stargazers_url"
        case contributorsURL = "contributors_url"
        case subscribersURL = "subscribers_url"
        case subscriptionURL = "subscription_url"
        case commitsURL = "commits_url"
        case gitCommitsURL = "git_commits_url"
        case commentsURL = "comments_url"
        case issueCommentURL = "issue_comment_url"
        case contentsURL = "contents_url"
        case compareURL = "compare_url"
        case mergesURL = "merges_url"
        case archiveURL = "archive_url"
        case downloadsURL = "downloads_url"
        case issuesURL = "issues_url"
        case pullsURL = "pulls_url"
        case milestonesURL = "milestones_url"
        case notificationsURL = "notifications_url"
        case labelsURL = "labels_url"
        case releasesURL = "releases_url"
        case deploymentsURL = "deployments_url"
    }
}

