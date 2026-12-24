//
//  XCServerAccountType.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 25.09.23.
//

import Foundation

enum XCServerAccountType  :  String, Identifiable, Hashable, Codable {
       
        var id: String {self.rawValue}

        case GITHUB 
}
