//
//  XCToolBarStore.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 21.09.23.
//

import SwiftUI
  
struct XCToolBarStore: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some ToolbarContent {
        ToolbarItem {
            Button("Store", systemImage: Image.XCImageName_Store) {
                mainViewCont.shwoStoreSheet.toggle()
            }
        }
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarStore()}
    } detail: {
        Text("Test")
          
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
 
