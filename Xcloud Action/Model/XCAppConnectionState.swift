//
//  XCAppConnectionState.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 26.09.23.
//

import Foundation
import SwiftUI

import Combine
import SwiftData
import Network

enum XCAppConnectionState {
    case ONLINE
    case OFFLNINE
    case NEEDACCOUNT
    case NEEDPROJECT
    case SNYCING
    
    var text:String {
        switch self {
        case .ONLINE : return "Online"
        case .OFFLNINE: return "Offline"
        case .NEEDACCOUNT: return "Need Account"
        case .NEEDPROJECT: return "Need Project"
        case .SNYCING: return "Syncing"
        }
    }
    
    var systemImage:String {
        switch self {
        case .ONLINE : return Image.XCImageName_Online
        case .OFFLNINE: return Image.XCImageName_Offline
        case .NEEDACCOUNT: return Image.XCImageName_Account
        case .NEEDPROJECT: return Image.XCImageName_Project
        case .SNYCING: return Image.XCImageName_SNYCING
        }
    }
    
    var imageScale: Image.Scale {
        switch self {
        case .ONLINE : return .small
        case .OFFLNINE: return .small
        case .NEEDACCOUNT: return .small
        case .NEEDPROJECT: return .small
        case .SNYCING: return .small
        }
    }
    
    var systemImageColor:Color {
        switch self {
        case .ONLINE : return .green
        case .OFFLNINE: return .secondary
        case .NEEDACCOUNT: return .yellow
        case .NEEDPROJECT: return .yellow
        case .SNYCING: return .secondary
        }
    }
    
    var error:Error? {
        switch self {
        case .ONLINE : return nil
        case .OFFLNINE: return GitHubError.offline
        case .NEEDACCOUNT: return nil
        case .NEEDPROJECT: return nil
        case .SNYCING: return nil
        }
    }
}
