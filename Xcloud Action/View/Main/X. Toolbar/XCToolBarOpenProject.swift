//
//  XCToolBarOpenProject.swift
//  Xcloud Action
//

import SwiftUI

/// Opens the repository selected in the sidebar on GitHub.
struct XCToolBarOpenProject: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    @Environment(\.openURL) private var openURL
    var body: some ToolbarContent {
        let link = mainViewCont.sidebarProject?.link
        ToolbarItem {
            Button("Show Project Online", systemImage: Image.XCImageName_LinkWeb) {
                if let link { openURL(link) }
            }
            .disabled(link == nil)
            .help("Show Project Online")
        }
    }
}

#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarOpenProject()}
    } detail: {
        Text("Test")
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
