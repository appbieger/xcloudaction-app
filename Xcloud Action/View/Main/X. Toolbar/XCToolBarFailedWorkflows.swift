//
//  XCToolBarFailedWorkflows.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI

struct XCToolBarFailedWorkflows: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some ToolbarContent {
        ToolbarItem(placement: .status) {
            if mainViewCont.hasfaildWorkflows {
                Button {
                    mainViewCont.showFailedWorkflows()
                } label: {
                    HStack(spacing: 2.0) {
                        Image(systemName:  XCRunStatusType.ERROR.systemImageFill).foregroundColor(XCRunStatusType.ERROR.imageColor)
                            .imageScale(.medium)
                        Text("\(mainViewCont.faildWorkflows.count)")
                            .font(.callout)
                    }
                    // Keeps icon and count clear of the status field and the rounded toolbar edge (macOS 26+).
                    .padding(.horizontal, 8)
                }.buttonStyle(.borderless)
            }
          
        }
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test")
           
    } detail: {
        Text("Test")
            .toolbar {XCToolBarFailedWorkflows()}
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
 
