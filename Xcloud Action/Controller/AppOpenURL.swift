//
//  AppOpenURL.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 28.09.23.
//

import Foundation

extension Xcloud_ActionApp {
    func appOpenURL(url: URL ) {
        switch url.deepLinkIdentifier {
        case .addaccount:
            Task {
                // xcloudaction://addaccount?type=github&token=3f26e503a05b2c2a7dc0&state=lr3np4CMtJ9Wgh9FmH4H
                // xcloudaction://addaccount?type=github&token=gh&state=lr3np4CMtJ9Wgh9FmH4H&serverid=xcloudaction 
                await mainViewCont.handle(url: url)
            }
        default: return
        }
    }
}
