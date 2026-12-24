//
//  XCToolBarAccount.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI

struct XCToolBarAccount: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some ToolbarContent {
        ToolbarItem {
            Button("Account", systemImage: Image.XCImageName_Account) {
                mainViewCont.shwoAccountSheet.toggle()
            }
        }
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarAccount()}
    } detail: {
        Text("Test")
          
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
 
