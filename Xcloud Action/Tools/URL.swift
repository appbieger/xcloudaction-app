//
//  URL.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 26.08.23.
//

import Foundation

extension Optional: RawRepresentable where Wrapped: Codable {
    public var rawValue: String {
        guard let data = try? JSONEncoder().encode(self),
              let json = String(data: data, encoding: .utf8)
        else {
            return "{}"
        }
        return json
    }

    public init?(rawValue: String) {
        guard let data = rawValue.data(using: .utf8),
              let value = try? JSONDecoder().decode(Self.self, from: data)
        else {
            return nil
        }
        self = value
    }
}

extension Collection where Indices.Iterator.Element == Index {
    public subscript(safeIndex index: Index) -> Iterator.Element? {
        return (startIndex <= index && index < endIndex) ? self[index] : nil
    }
}

extension Collection {
    subscript(optional index: Index) -> Iterator.Element? {
        return self.indices.contains(index) ? self[index] : nil
    }
}

extension URL {
    func workflowURLByPassingPath(path: String) -> URL? {
        let conPath = path.replacingOccurrences(of: "dynamic/", with: "")
        return URL(string: "https://github.com/\(self.pathComponents[optional: 1] ?? "")/\(self.pathComponents[optional: 2] ?? "")/actions/workflows/\(conPath)")
    }

    init?(string: String?) {
        self.init(string: string ?? "")
    }

    static func flutterImage() -> URL {
        URL(string:"https://avatars.githubusercontent.com/u/14101776?s=200&v=4")!
    }
    static func flutter() -> URL {
        URL(string:"https://github.com/flutter/flutter")!
    }

    static func flutterRun1() -> URL {
        URL(string:"https://github.com/flutter/flutter")!
    }
    static func flutterRun2() -> URL {
        URL(string:"https://github.com/flutter/flutter")!
    }

    static func VSCodeImage() -> URL {
        URL(string:"https://avatars.githubusercontent.com/u/6154722?s=48&v=4")!
    }
    static func VSCode() -> URL {
        URL(string:"https://github.com/microsoft/vscode")!
    }

    static func gitHubURL() -> URL {
        URL(string: "https://github.com")!
    }

        static func xcmodelURL(_ baseURL: URL?, id: String) -> URL {
            let base = baseURL ?? URL(string: "xcloudaction://model")!
            return base.appendingPathComponent(id.urlEncoded()!)
        }
    
    static func appbiegerImage() -> URL {
        URL(string:"https://avatars.githubusercontent.com/u/5268767?v=4")!
    }
    
    static func joconoImage() -> URL {
        URL(string:"https://avatars.githubusercontent.com/u/116795436?v=4")!
    }
    
    static func xcloudactionImage() -> URL {
        URL(string:"https://github.com/account")!
    }
}

extension String {
    func trunc(length: Int, trailing: String = "…") -> String {
        let maxLength = length - trailing.count
        guard maxLength > 0, !self.isEmpty, self.count > length else {
            return self
        }
        return self.prefix(maxLength) + trailing
    }

    func urlEncoded() -> String? {
        addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)?
            .replacingOccurrences(of: "&", with: "%26")
    }

}

extension URL {
    public var queryParameters: [String: String]? {
        guard
            let components = URLComponents(url: self, resolvingAgainstBaseURL: true),
            let queryItems = components.queryItems else { return nil }
        return queryItems.reduce(into: [String: String]()) { (result, item) in
            result[item.name] = item.value
        }
    }
}
 
