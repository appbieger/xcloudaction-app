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
final class XCServerAccountRepo {
    var timestamp: Date
    var name: String
    var serverId: String
    var image: URL?
    var link: URL?
    @Attribute(.unique) public var path: String
    
    init(timestamp: Date, name: String, serverId: String, image: URL? = nil, link: URL? = nil, path: String) {
        self.timestamp = timestamp
        self.name = name
        self.serverId = serverId
        self.image = image
        self.link = link
        self.path = path
    }
    init(timestamp: Date = Date(), path: String , name: String, serverId: String , image: URL? = nil, link: URL? = nil) {
        self.timestamp = timestamp
        self.name = name
        self.serverId = serverId
        self.image = image
        self.link = link
        self.path = path
    }
    
    func asStruct() -> XCServerAccountRepoStruct {
        XCServerAccountRepoStruct(
            timestamp : timestamp,
            name : name,
            serverId : serverId,
            image : image,
            link : link,
            path : path
        )
    }
    
    static  func fromStruct(_ data : XCServerAccountRepoStruct) -> XCServerAccountRepo {
        XCServerAccountRepo(
            timestamp : data.timestamp,
            name : data.name,
            serverId : data.serverId,
            image : data.image,
            link : data.link,
            path : data.path
        )
    }
}

struct XCServerAccountRepoStruct: JSONReadableWritable {
    
    var timestamp: Date
    var name: String
    var serverId: String
    var image: URL?
    var link: URL?
    var path: String
    
}
