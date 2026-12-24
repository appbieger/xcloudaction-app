import Foundation

extension Date {
    static func fromGitHUBDateString(_  date: String?) -> Date? {
        ISO8601DateFormatter().date(from: date ?? "")
    }
}

extension URL {
    func gitHubAccountName () -> String? {
        self.pathComponents[optional: 1]
    }

    func gitHubReposetoryName () -> String? {
        self.pathComponents[optional: 2]
    }

    func gitHubAccountURL () -> URL? {
        guard let gitHubReposetoryName = self.gitHubReposetoryName() else { return nil }

        return URL(string: "https://github.com/\(gitHubReposetoryName)")
    }

    func gitHubProjectName () -> String? {
        guard let gitHubAccountName = gitHubAccountName() else { return nil }
        guard let gitHubReposetoryName = gitHubReposetoryName() else { return nil }

        return String("\(gitHubAccountName)/\(gitHubReposetoryName)")
    }

    func gitHubProjectURL () -> URL? {
        guard let gitHubProjectName = gitHubProjectName()  else { return nil }
        return URL(string: "https://github.com/\(gitHubProjectName)")
    }
}
