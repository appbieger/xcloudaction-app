//
//  XCToolBarAddProject.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI

struct XCToolBarAddProject: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button("Project", systemImage: "plus") {
                mainViewCont.shwoProjectSheet.toggle()
            }
        }
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarAddProject()}
    } detail: {
        Text("Test")
          
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
 
