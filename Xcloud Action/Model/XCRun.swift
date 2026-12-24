//
//  Model.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 07.09.23.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class XCRun: Identifiable {
    var id: String {
        self.path
    }
    var timestamp: Date
    var name: String
    @Attribute(.unique) public var path: String
    var serverId: String
    
    var link: URL?
    
    var runStatus_: String = ""
    var runStatus: XCRunStatusType {
        get { XCRunStatusType(rawValue: runStatus_)  ?? .UNDEFINED}
        set { runStatus_ = newValue.rawValue}
    }
    
    var runNumber: Int = -1
    var breadcrumps: String
    
    var runConclusion: String?
    var runReason: String?
    var commitMessage: String = ""
    
    var brancheName: String = ""
    var brancheLink: URL?
    var commitSHA: String?
    var commitLink: URL?
    
    var commitActorUserName: String?
    var commitActorUserLink: URL?
    var commitActorUserImageUrl: URL?
    var start: Date?
    var end: Date?
    var endExpected: Date?
    var duration: TimeInterval =  -1
    var durationExpected: TimeInterval?
    var projectName: String
    var workflowName: String
    var projectPath: String
    var workflowPath: String
    var projectImage: URL?
    
    var isLocked_: Int?
    var isLocked: Bool {
        get { isLocked_ == 1}
        set { isLocked_ = newValue ? 1 : 0}
    }
    
    var isRunning: Bool {
        switch (runStatus) {
        case .RUN : return true
        default : return false
        }
    }
    
    var date : Date
    
    // swiftlint:disable:next line_length
    init(timestamp: Date, name: String, path: String, serverId: String, link: URL? = nil, runStatus_: String, runNumber: Int, breadcrumps: String, runConclusion: String? = nil, runReason: String? = nil, commitMessage: String, brancheName: String, brancheLink: URL? = nil, commitSHA: String? = nil, commitLink: URL? = nil, commitActorUserName: String? = nil, commitActorUserLink: URL? = nil, commitActorUserImageUrl: URL? = nil, start: Date? = nil, end: Date? = nil, endExpected: Date? = nil, duration: TimeInterval, durationExpected: TimeInterval? = nil, projectName: String, workflowName: String, projectPath: String, workflowPath: String, projectImage: URL? = nil, date: Date) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.link = link
        self.runStatus_ = runStatus_
        self.runNumber = runNumber
        self.breadcrumps = breadcrumps
        self.runConclusion = runConclusion
        self.runReason = runReason
        self.commitMessage = commitMessage
        self.brancheName = brancheName
        self.brancheLink = brancheLink
        self.commitSHA = commitSHA
        self.commitLink = commitLink
        self.commitActorUserName = commitActorUserName
        self.commitActorUserLink = commitActorUserLink
        self.commitActorUserImageUrl = commitActorUserImageUrl
        self.start = start
        self.end = end
        self.endExpected = endExpected
        self.duration = duration
        self.durationExpected = durationExpected
        self.projectName = projectName
        self.workflowName = workflowName
        self.projectPath = projectPath
        self.workflowPath = workflowPath
        self.projectImage = projectImage
        self.date = date
    }
    
    init(timestamp: Date, name: String, path: String, serverId: String, date : Date = Date.now, link: URL? = nil, projectName: String,workflowName: String , projectPath: String,workflowPath: String , projectImage: URL? = nil ) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.date = date
        self.link = link
        self.workflowName = workflowName
        self.projectName = projectName
        self.projectPath = projectPath
        self.workflowPath = workflowPath
        self.projectImage = projectImage
        self.breadcrumps = "\(projectName)/\(workflowName)"
    }
    
    static var preview1: XCRun {
        XCRun(timestamp: Date.now, name: "Autorun on commt by Nixo Stee",
              path: "demo1XCRun_Path", serverId: "demo1XCRun", projectName: "flutter", workflowName: "build", projectPath: "flutter", workflowPath: "build", projectImage: URL.flutterImage())
    }
    
    static var preview2: XCRun {
        XCRun(timestamp: Date.now, name: "fist build", path: "demo2XCRun_Path",
              serverId: "demo2XCRun", projectName: "flutter", workflowName: "build", projectPath: "flutter", workflowPath: "build", projectImage: URL.flutterImage())
    }
    
    static var preview3: XCRun {
        
        XCRun(timestamp: Date.now + 100000, name: "lroumipsim\(UUID().uuidString)",
              path: "demo3XCRun_Path\(UUID().uuidString)", serverId: "demo3XCRun\(UUID().uuidString)", projectName: "flutter", workflowName: "build", projectPath: "flutter", workflowPath: "build", projectImage: URL.flutterImage())
    }
    
    static var preview4: XCRun {
        let run1 =
        XCRun(timestamp: Date.now + 100000, name: "lroumipsim\(UUID().uuidString)",
              path: "demo3XCRun_Path\(UUID().uuidString)", serverId: "demo3XCRun\(UUID().uuidString)", projectName: "flutter", workflowName: "build", projectPath: "flutter", workflowPath: "build", projectImage: URL.flutterImage() )
        
        run1.runStatus_ = XCRunStatusType.ERROR.rawValue
        return run1
    }
    
    static var previewCollection1: [XCRun] = [.preview1, .preview2, .preview3, .preview4]
    
    func asStruct() -> XCRunStruct {
        XCRunStruct(
            timestamp : timestamp,
            name : name,
            path : path,
            serverId : serverId,
            link : link,
            runStatus_ : runStatus_,
            runNumber : runNumber,
            breadcrumps : breadcrumps,
            runConclusion : runConclusion,
            runReason : runReason,
            commitMessage : commitMessage,
            brancheName : brancheName,
            brancheLink : brancheLink,
            commitSHA : commitSHA,
            commitLink : commitLink,
            commitActorUserName : commitActorUserName,
            commitActorUserLink : commitActorUserLink,
            commitActorUserImageUrl : commitActorUserImageUrl,
            start : start,
            end : end,
            endExpected : endExpected,
            duration : duration,
            durationExpected : durationExpected,
            projectName : projectName,
            workflowName : workflowName,
            projectPath : projectPath,
            workflowPath : workflowPath,
            projectImage : projectImage,
            date : date
        )
    }
    
    static  func fromStruct(_ data : XCRunStruct) -> XCRun {
        XCRun(
            timestamp : data.timestamp,
            name : data.name,
            path : data.path,
            serverId : data.serverId,
            link : data.link,
            runStatus_ : data.runStatus_,
            runNumber : data.runNumber,
            breadcrumps : data.breadcrumps,
            runConclusion : data.runConclusion,
            runReason : data.runReason,
            commitMessage : data.commitMessage,
            brancheName : data.brancheName,
            brancheLink : data.brancheLink,
            commitSHA : data.commitSHA,
            commitLink : data.commitLink,
            commitActorUserName : data.commitActorUserName,
            commitActorUserLink : data.commitActorUserLink,
            commitActorUserImageUrl : data.commitActorUserImageUrl,
            start : data.start,
            end : data.end,
            endExpected : data.endExpected,
            duration : data.duration,
            durationExpected : data.durationExpected,
            projectName : data.projectName,
            workflowName : data.workflowName,
            projectPath : data.projectPath,
            workflowPath : data.workflowPath,
            projectImage : data.projectImage,
            date : data.date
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

struct XCRunStruct: JSONReadableWritable {
    
    var timestamp: Date
    var name: String
    var path: String
    var serverId: String
    var link: URL?
    var runStatus_: String
    var runNumber: Int = -1
    var breadcrumps: String
    var runConclusion: String?
    var runReason: String?
    var commitMessage: String = ""
    var brancheName: String = ""
    var brancheLink: URL?
    var commitSHA: String?
    var commitLink: URL?
    var commitActorUserName: String?
    var commitActorUserLink: URL?
    var commitActorUserImageUrl: URL?
    var start: Date?
    var end: Date?
    var endExpected: Date?
    var duration: TimeInterval =  -1
    var durationExpected: TimeInterval?
    var projectName: String
    var workflowName: String
    var projectPath: String
    var workflowPath: String
    var projectImage: URL?
    var date : Date
    
}

/*
 
 timestamp = newValue.timestamp
 name = newValue.name
 path = newValue.path
 serverId = newValue.serverId
 link = newValue.link
 runStatus_ = newValue.runStatus_
 runNumber = newValue.runNumber
 breadcrumps = newValue.breadcrumps
 runConclusion = newValue.runConclusion
 runReason = newValue.runReason
 commitMessage = newValue.commitMessage
 brancheName = newValue.brancheName
 brancheLink = newValue.brancheLink
 commitSHA = newValue.commitSHA
 commitLink = newValue.commitLink
 commitActorUserName = newValue.commitActorUserName
 commitActorUserLink = newValue.commitActorUserLink
 commitActorUserImageUrl = newValue.commitActorUserImageUrl
 start = newValue.start
 end = newValue.end
 endExpected = newValue.endExpected
 duration = newValue.duration
 durationExpected = newValue.durationExpected
 projectName = newValue.projectName
 workflowName = newValue.workflowName
 projectPath = newValue.projectPath
 workflowPath = newValue.workflowPath
 projectImage = newValue.projectImage
 date = newValue.date
 */
