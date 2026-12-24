//
//  Model.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 07.09.23.
//

import Foundation
import SwiftData
import SwiftUI
import Security

/// GitHub-Tokens liegen im Schlüsselbund. Die SwiftData-Spalte `token` hält nur noch `tokenInKeychainMarker`
/// (oder bei Altdaten den Klartext-Token, bis `moveTokenToKeychain()` ihn umzieht).
let tokenInKeychainMarker = "keychain"

enum TokenKeychain {
    private static let service = "com.xcloudaction.github-token"

    private static func query(_ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    static func read(_ account: String) -> String? {
        var query = query(account)
        query[kSecReturnData as String] = true
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// `nil` löscht den Eintrag. Gibt `false` zurück, wenn der Schlüsselbund das Speichern verweigert.
    @discardableResult
    static func save(_ token: String?, for account: String) -> Bool {
        SecItemDelete(query(account) as CFDictionary)
        guard let token else { return true }
        var query = query(account)
        query[kSecValueData as String] = Data(token.utf8)
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }
}

@Model
final class XCServerAccount: Identifiable, ServerFetchStatus {
    var id: String {
        self.path
    }
    var timestamp: Date
    var name: String?
    var wrappedName: String {
        name ?? "---"
    }

    @Attribute(.unique) public var path: String
    var serverId: String?
    /// Nicht direkt lesen/schreiben – `accessToken` benutzen.
    var token: String?
    var image: URL?
    var link: URL?

    var accessToken: String? {
        get { token == tokenInKeychainMarker ? TokenKeychain.read(path) : token }
        set {
            guard let newValue else {
                TokenKeychain.save(nil, for: path)
                token = nil
                return
            }
            // ponytail: verweigert der Schlüsselbund, bleibt der Token wie früher in SwiftData, damit der Login nicht verloren geht
            token = TokenKeychain.save(newValue, for: path) ? tokenInKeychainMarker : newValue
        }
    }

    /// Zieht einen Klartext-Token aus älteren Versionen in den Schlüsselbund um.
    func moveTokenToKeychain() {
        if let token, token != tokenInKeychainMarker { accessToken = token }
    }

    var isRequestingToken: Bool {
        token == nil
    }
    
    var canFetchAccount: Bool {
        !isRequestingToken
    }
    
    var serverType_: String = ""
    var serverType: XCServerAccountType {
        get { XCServerAccountType(rawValue: serverType_)  ?? .GITHUB}
        set { serverType_ = newValue.rawValue}
    }
    
    var status: String {
        if isRequestingToken {
            return "Requesting Token"
        }
        if hasError {
            return "Error"
        }
        
        return "Online"
    }
  
    var lastFetchStartTime: Date?
    var lastFetchEndTime: Date?
    var isFetching_: String?
    var fetchError: String?
    
    @Relationship(deleteRule: .cascade)
    var repos:[XCServerAccountRepo]
  
    // swiftlint:disable:next line_length
    init(timestamp: Date, name: String? = nil, path: String, serverId: String? = nil, token: String? = nil, image: URL? = nil, link: URL? = nil, serverType_: String, lastFetchStartTime: Date? = nil, lastFetchEndTime: Date? = nil, isFetching_: String? = nil, fetchError: String? = nil, repos: [XCServerAccountRepo]) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.token = token
        self.image = image
        self.link = link
        self.serverType_ = serverType_
        self.lastFetchStartTime = lastFetchStartTime
        self.lastFetchEndTime = lastFetchEndTime
        self.isFetching_ = isFetching_
        self.fetchError = fetchError
        self.repos = repos
    }
    
    init(timestamp: Date = Date.now, name: String = "", path: String = UUID().uuidString, serverId: String? = nil, token: String? = nil, image: URL? = nil, link: URL? = nil , repos: [XCServerAccountRepo] = [], serverType: XCServerAccountType = .GITHUB) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.token = token
        self.image = image
        self.link = link
        self.repos = repos
        self.serverType = serverType
    }
    
    static var preview1: XCServerAccount {
        XCServerAccount(timestamp: Date.now, name: "demo1XCServerAccount", path: "demo1XCServerAccount_Path", serverId: "demo1XCServerAccount", token:  "gho_previewTokenNotReal", image: URL.appbiegerImage())
    }
    
    static var preview2: XCServerAccount {
        XCServerAccount(timestamp: Date.now, name: "demo2XCServerAccount", path: "demo2XCServerAccount_Path", serverId: "demo2XCServerAccount", token:  "gho_previewTokenNotReal")
    }
    
    static var preview3: XCServerAccount {
        XCServerAccount(timestamp: Date.now, name: "jocono", path: "joconopath", serverId: "jocono", token:  "gho_previewTokenNotReal", image: URL.joconoImage())
    }
    static var preview4: XCServerAccount {
        XCServerAccount(timestamp: Date.now, name: "xcloduaction", path: "xcloudactionpath", serverId: "xcloudaction", token:  nil , image: URL.xcloudactionImage())
    }
    
    static var preview5: XCServerAccount {
        XCServerAccount(timestamp: Date.now, name: "appbieger", path: "appbiegerpath", serverId: "demo2XCServerAdsfccount", token:  nil , image: URL.appbiegerImage())
    }
    
    static var previewCollection1: [XCServerAccount] = [.preview1, .preview2, .preview3, .preview4, .preview5]
    
    func asStruct() -> XCServerAccountStruct {
        XCServerAccountStruct(
            timestamp: timestamp,
            name:  name,
            path:  path,
            serverId:  serverId,
            token:  nil, // Tokens werden nicht exportiert; nach dem Import neu anmelden
            image:  image,
            link:  link,
            serverType_:  serverType_,
            lastFetchStartTime:  lastFetchStartTime,
            lastFetchEndTime:  lastFetchEndTime,
            isFetching_:  isFetching_,
            fetchError:  fetchError,
            repos: repos.map {$0.asStruct()}
        )
    }
    
    static  func fromStruct(_ data : XCServerAccountStruct) -> XCServerAccount {
        let account = XCServerAccount(
            timestamp:data.timestamp,
            name: data.name,
            path: data.path,
            serverId: data.serverId,
            token: nil,
            image: data.image,
            link: data.link,
            serverType_: data.serverType_,
            lastFetchStartTime: data.lastFetchStartTime,
            lastFetchEndTime: data.lastFetchEndTime,
            isFetching_: data.isFetching_,
            fetchError: data.fetchError,
            repos:   data.repos.map {XCServerAccountRepo.fromStruct($0) }
        )
        account.accessToken = data.token // ältere Exportdateien enthalten noch Tokens
        return account
    }
}

struct XCServerAccountStruct: JSONReadableWritable {
    
    var timestamp: Date
    var name: String?
    var path: String
    var serverId: String?
    var token: String?
    var image: URL?
    var link: URL?
    var serverType_: String = ""
    var lastFetchStartTime: Date?
    var lastFetchEndTime: Date?
    var isFetching_: String?
    var fetchError: String?
    var repos:[XCServerAccountRepoStruct]
    
}
 
