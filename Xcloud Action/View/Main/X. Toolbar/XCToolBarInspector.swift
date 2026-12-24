//
//  XCToolBarInspector.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI
 
struct XCToolBarInspector: ToolbarContent {
 
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some ToolbarContent {
        ToolbarItem {
            Button(action: {
                mainViewCont.shwoInspectorView.toggle()
            }) {
                Label("Sidebar", systemImage: "sidebar.right")
            }
        }
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarInspector()}
    } detail: {
        Text("Test")
    }
}
 
