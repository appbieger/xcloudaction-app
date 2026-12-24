//
//  Experience.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 11.09.23.
//

import Foundation
import SwiftUI
enum Experience: String, Identifiable, CaseIterable, Codable {
    var id: String { rawValue }
    
    case home
    case workflows
    case run
    case store
    
    var imageName: String {
        switch self {
        case .home: Image.XCImageName_Home
        case .workflows: Image.XCImageName_Workflow
        case .run: Image.XCImageName_Run
        case .store: Image.XCImageName_Store
        }
    }
    
    var localizedName: LocalizedStringKey {
        switch self {
        case .home: "Home"
        case .workflows: "Workflows"
        case .run: "Run"
        case .store: "Store"
        }
    }
    
    var localizedDescription: LocalizedStringKey {
        switch self {
        case .home: "home"
        case .workflows: "workflows"
        case .run: "run"
        case .store: "store"
        }
    }
    
    static let sidebarItems = [Experience.home, Experience.workflows, Experience.run]
    static let menuebarItems = [  Experience.workflows, Experience.run]
}
 
