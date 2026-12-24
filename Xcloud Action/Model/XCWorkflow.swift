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
final class XCWorkflow: Identifiable, ServerFetchStatus {
    
    var id: String {
        self.path
    }
    var timestamp: Date
    var name: String
    var projectName: String
    @Attribute(.unique) public var path: String
    var serverId: String
    var lastRun: XCRun?
    
    @Relationship(deleteRule: .cascade)  var runs: [XCRun]
    var isFetching_: String?
    var image: URL?
    var link: URL?
    
    var runStatus_: String = ""
    var runStatus: XCRunStatusType { 
        get { XCRunStatusType(rawValue: runStatus_)  ?? .UNDEFINED}
        set { runStatus_ = newValue.rawValue}
    }
    var runEndExpected: Date? {
        lastRun?.endExpected
    }
    
    var runDurationExpected: TimeInterval? {
        lastRun?.durationExpected
    }
    
    var isLocked_: Int?
    var isLocked: Bool {
        get { isLocked_ == 1}
        set { isLocked_ = newValue ? 1 : 0}
    }
    
    var canShwoProgress: Bool {
        ( runEndExpected != nil )  &&  (runDurationExpected != nil )
    }
    var breadcrumps: String
    
    var lastFetchStartTime: Date?
    var lastFetchEndTime: Date?
    var fetchError: String?
    
    func updateLastRun() {
        let runsSorted = runs.sorted(using: [  KeyPathComparator(\.date, order: .reverse)   ])
        lastRun =  runsSorted.first
        
        let endExpected =  getExpectedEndTime(startDate: lastRun?.start, lastRunDurations:  Array(runsSorted.prefix(10)).map {$0.duration}.compactMap {$0})
        
        lastRun?.endExpected  = endExpected.0
        lastRun?.durationExpected  = endExpected.1
        runStatus =  lastRun?.runStatus ?? .UNDEFINED
        
    }
    
    func getExpectedEndTime(startDate: Date?, lastRunDurations: [TimeInterval]) -> (Date?, TimeInterval?) {
        guard let startDate = startDate else { return (nil,nil) }
        let cleanRunDurations = lastRunDurations.filter {$0 > 0}
        guard cleanRunDurations.count > 0 else { return (nil,nil) }
        
        let sum = cleanRunDurations.reduce(0, +)
        let lastRunDuration =  sum / Double(cleanRunDurations.count)
        
        return (startDate.addingTimeInterval(lastRunDuration) , lastRunDuration)
    }
    
    // swiftlint:disable:next line_length
    init(timestamp: Date, name: String, projectName: String, path: String, serverId: String, lastRun: XCRun? = nil, runs: [XCRun], isFetching_: String? = nil, image: URL? = nil, link: URL? = nil, runStatus_: String, breadcrumps: String, lastFetchStartTime: Date? = nil, lastFetchEndTime: Date? = nil, fetchError: String? = nil) {
        self.timestamp = timestamp
        self.name = name
        self.projectName = projectName
        self.path = path
        self.serverId = serverId
        self.lastRun = lastRun
        self.runs = runs
        self.isFetching_ = isFetching_
        self.image = image
        self.link = link
        self.runStatus_ = runStatus_
        self.breadcrumps = breadcrumps
        self.lastFetchStartTime = lastFetchStartTime
        self.lastFetchEndTime = lastFetchEndTime
        self.fetchError = fetchError
    }
    
    init(timestamp: Date, name: String, path: String, serverId: String, runs: [XCRun] = [], isFetching: Bool = false, image: URL? = nil ,  link: URL? = nil, projectName: String) {
        self.timestamp = timestamp
        self.name = name
        self.path = path
        self.serverId = serverId
        self.runs = runs
        self.link = link
        self.image = image
        self.isFetching_ = isFetching ? "1" : "0"
        self.projectName = projectName
        self.breadcrumps = "\(projectName)/\(name)"
        updateLastRun()
    }
    
    static var preview1: XCWorkflow {
        XCWorkflow(timestamp: Date.now, name: "build Main", path: "demo1XCWorkflow_Path", serverId: "demo1XCWorkflow", projectName: "projectName")
    }
    
    static var preview2: XCWorkflow {
        XCWorkflow(timestamp: Date.now, name: "codecoverage", path: "demo2XCWorkflow_Path", serverId: "demo2XCWorkflow", projectName: "projectName")
    }
    
    static var preview3: XCWorkflow {
        XCWorkflow(timestamp: Date.now, name: "lroumipsim\(UUID().uuidString)", path: "demo2XCWorkflow_Path\(UUID().uuidString)", serverId: "demo2XCWorkflow\(UUID().uuidString)", projectName: "projectName")
    }
    
    static var preview4: XCWorkflow {
        let workflow =         XCWorkflow(timestamp: Date.now, name: "lroumipsim\(UUID().uuidString)", path: "demo2XCWorkflow_Path\(UUID().uuidString)", serverId: "demo2XCWorkflow\(UUID().uuidString)", projectName: "projectName")
        workflow.runs = [XCRun.preview4]
        workflow.updateLastRun()
        return workflow
    }
    
    static var previewCollection1: [XCWorkflow] = [.preview1, .preview2, .preview3, .preview4]
    
    func asStruct() -> XCWorkflowStruct {
        XCWorkflowStruct(
            timestamp : timestamp,
            name : name,
            projectName : projectName,
            path : path,
            serverId : serverId,
            lastRun : lastRun?.asStruct(),
            runs : runs.map {$0.asStruct()},
            isFetching_ : isFetching_,
            image : image,
            link : link,
            runStatus_ : runStatus_,
            breadcrumps : breadcrumps,
            lastFetchStartTime : lastFetchStartTime,
            lastFetchEndTime : lastFetchEndTime,
            fetchError : fetchError
        )
    }
    
    static  func fromStruct(_ data : XCWorkflowStruct) -> XCWorkflow {
        XCWorkflow(
            timestamp : data.timestamp,
            name : data.name,
            projectName : data.projectName,
            path : data.path,
            serverId : data.serverId,
            lastRun : (data.lastRun != nil) ? XCRun.fromStruct(data.lastRun!) : nil ,
            runs :  data.runs.map { XCRun.fromStruct($0) }    ,
            isFetching_ : data.isFetching_,
            image : data.image,
            link : data.link,
            runStatus_ : data.runStatus_,
            breadcrumps : data.breadcrumps,
            lastFetchStartTime : data.lastFetchStartTime,
            lastFetchEndTime : data.lastFetchEndTime,
            fetchError : data.fetchError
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

struct XCWorkflowStruct: JSONReadableWritable {
    
    var timestamp: Date
    var name: String
    var projectName: String
    var path: String
    var serverId: String
    var lastRun: XCRunStruct?
    var runs: [XCRunStruct]
    var isFetching_: String?
    var image: URL?
    var link: URL?
    var runStatus_: String = ""
    var breadcrumps: String
    var lastFetchStartTime: Date?
    var lastFetchEndTime: Date?
    var fetchError: String?
    
}
