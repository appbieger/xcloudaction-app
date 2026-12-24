//
//  XCApp.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 27.09.23.
//

import Foundation

struct XCAppStruct:   JSONReadableWritable {
    
    var projects: [XCProjectStruct] = []

}

protocol JSONReadableWritable: Codable {
    var asJson: String { get }
}

extension JSONReadableWritable {
    var asJson: String {
        let encoder = JSONEncoder()
    
        do {
            let data = try encoder.encode(self)
         
         return String(data: data, encoding: .utf8) ?? ""
        } catch {
            return "\(error.localizedDescription)"
        }
    }
}
