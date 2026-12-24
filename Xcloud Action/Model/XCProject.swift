import Foundation
import SwiftData
import SwiftUI

@Model
final class XCProject: Identifiable, ServerFetchStatus, Equatable {
    var id: String {
        self.path
    }
    var timestamp: Date
    var name: String
    @Attribute(.unique) public var path: String 
    var serverId: String
    
    @Relationship(deleteRule: .cascade) var workflows: [XCWorkflow]
    
    func hasChildWithPath(_ path: String) -> Bool {
        (workflows.first {$0.path == path} != nil)
    }
    
    var account: XCServerAccount?
    var image: URL?
    var link: URL?
    
    var lastFetchStartTime: Date?
    var lastFetchEndTime: Date?
    var isFetching_: String?
    var fetchError: String?
    
    var isLocked_: Int?
    var isLocked: Bool {
        get { isLocked_ == 1}
        set { isLocked_ = newValue ? 1 : 0}
    }
    
    var projectStatus_: String?
    var projectStatus: XCRunStatusType? {
        get { XCRunStatusType(rawValue: projectStatus_ ?? "")  ?? .UNDEFINED}
        set { projectStatus_ = newValue.rawValue}
    }

    // swiftlint:disable:next line_length
    init(timestamp: Date, name: String, path: String, serverId: String, workflows: [XCWorkflow], account: XCServerAccount? = nil, image: URL? = nil, link: URL? = nil, lastFetchStartTime: Date? = nil, lastFetchEndTime: Date? = nil, isFetching_: String? = nil, fetchError: String? = nil, projectStatus: XCRunStatusType? = .UNDEFINED) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.workflows = workflows
        self.account = account
        self.image = image
        self.link = link
        self.lastFetchStartTime = lastFetchStartTime
        self.lastFetchEndTime = lastFetchEndTime
        self.isFetching_ = isFetching_
        self.fetchError = fetchError
        self.projectStatus = projectStatus
    }
    
    // swiftlint:disable:next line_length
    init(timestamp: Date, name: String, path: String, serverId: String, workflows: [XCWorkflow] = [], account: XCServerAccount? = nil, image: URL? = nil , lastFetchStartTime: Date? = nil, lastFetchEndTime: Date? = nil, isFetching: Bool = false, link: URL? = nil, projectStatus: XCRunStatusType? = .UNDEFINED) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.workflows = workflows
        self.account = account
        self.image = image
        self.lastFetchStartTime = lastFetchStartTime
        self.lastFetchEndTime = lastFetchEndTime
        self.isFetching_ = isFetching ? "1" : "0"
        self.link = link
        self.projectStatus = projectStatus
    }
    
    static var preview1: XCProject {
        XCProject(timestamp: Date.now, name: "flutter/flutter", path: "demo1XCProject_Path", serverId: "flutter/flutter", workflows: [XCWorkflow.preview1, XCWorkflow.preview2], image: URL.flutterImage())
    }
//    , XCWorkflow.preview3, XCWorkflow.preview4
    
    static var preview2: XCProject {
        XCProject(timestamp: Date.now, name: "VSCode/VSCode", path: "demo2XCProject_Path", serverId: "microsoft/vscode", image: URL.VSCodeImage())
    }
    
    static var previewCollection1: [XCProject] = [.preview1, .preview2]
    
    func asStruct() -> XCProjectStruct {
        XCProjectStruct(
            timestamp : timestamp,
            name : name,
            path : path,
            serverId : serverId,
            workflows : workflows.map {$0.asStruct()},
            account : account?.asStruct(),
            image : image,
            link : link,
            lastFetchStartTime : lastFetchStartTime,
            lastFetchEndTime : lastFetchEndTime,
            isFetching_ : isFetching_,
            fetchError : fetchError,
            projectStatus_: projectStatus?.rawValue
        )
    }
    
    static  func fromStruct(_ data : XCProjectStruct) -> XCProject {
        XCProject(
            timestamp : data.timestamp,
            name : data.name,
            path : data.path,
            serverId : data.serverId,
            workflows : [], //  data.workflows.map {XCWorkflow.fromStruct($0) },
            account :   (data.account != nil) ? XCServerAccount.fromStruct(data.account!) : nil ,
            image : data.image,
            link : data.link,
            lastFetchStartTime : data.lastFetchStartTime,
            lastFetchEndTime : data.lastFetchEndTime,
            isFetching_ : data.isFetching_,
            fetchError : data.fetchError,
            projectStatus: XCRunStatusType(rawValue: data.projectStatus_ ?? "")
        )
    }

    var asJson: String {
        let encoder = JSONEncoder()
        let jsonStruc = self.asStruct()
        do {
            let data = try encoder.encode(jsonStruc)
         
         return String(data: data, encoding: .utf8) ?? ""
        } catch {
            return "\(error.localizedDescription)"
        }
    }
}

struct XCProjectStruct: JSONReadableWritable {
    
    var timestamp: Date
    var name: String
    var path: String
    var serverId: String
    var workflows: [XCWorkflowStruct]
    var account: XCServerAccountStruct?
    var image: URL?
    var link: URL?
    var lastFetchStartTime: Date?
    var lastFetchEndTime: Date?
    var isFetching_: String?
    var fetchError: String?
    var projectStatus_: String?
   
}
