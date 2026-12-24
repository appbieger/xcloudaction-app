//
//  XCToolBarRefresh.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI
 
struct XCToolBarRefresh: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some ToolbarContent { 
        ToolbarItem {
            Button("Refresh", systemImage: Image.XCImageName_REFRESH) {
                mainViewCont.fetchAllServerProjects()
            }
        }
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarRefresh()}
    } detail: {
        Text("Test")
          
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
 
