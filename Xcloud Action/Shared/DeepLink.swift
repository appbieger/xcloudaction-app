//
//  DeepLink.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 15.01.24.
//

import Foundation
 
enum DeepLinkIdentifier: Hashable {
  case githubtokenCallback, addaccount, project, workflow, run, account
}

extension URL {
  var isDeeplink: Bool {
    return scheme == "xcloudaction" // matches xcloudaction://<rest-of-the-url>
  }

  var deepLinkIdentifier: DeepLinkIdentifier? {
    guard isDeeplink else { return nil }

    switch host {
    case "githubtoken": return .githubtokenCallback // xcloudaction://githubtocken/
    case "addaccount": return .addaccount // matches xcloudaction://settings/
    default: return nil
    }
  }
    
    static  func deepLinkURLAddAccount(token:String, serverid: String) -> URL {
      URL(string: "xcloudaction://addaccount?type=github&token=\(token)&state=lr3np4CMtJ9Wgh9FmH4H&serverid=\(serverid)")!
    }
}
