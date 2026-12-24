//
//  XCDynamicTitle.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI

struct XCDynamicTitle: View {
    @Environment(\.mainViewCont) private var mainViewCont
    
    var navigationTitle : String {
        if mainViewCont.isHome {
            return "Home"
        }
        if mainViewCont.isRuns {
            return "All Runs"
        }
        if mainViewCont.isWorkflows {
            return "All Workflows"
        }
        
        if mainViewCont.isStore {
            return "Xcloud Action Pro"
        }
        return mainViewCont.selecedProject?.name ?? "Xcloud Action"
    }
    var navigationSubtitle : String? {
        if mainViewCont.isHome {
            return nil
        }
        if mainViewCont.isStore {
            return nil
        }
        if mainViewCont.isRuns {
            return "\(mainViewCont.runs.count) Runs"
        }
        if mainViewCont.isWorkflows {
            if mainViewCont.showAllWorkflows {
                return "\(mainViewCont.filteredWorkflows.count) Workflows -  \(mainViewCont.projects.count) Projects "
            } else {
                return "\(mainViewCont.filteredWorkflows.count) Workflows"
            }
         
        }
        return "\(mainViewCont.filteredWorkflows.count) Workflows"
    }
    
    var body: some View {
        HStack {
            if (navigationSubtitle != nil) {
                Text("").navigationSubtitle(navigationSubtitle ?? "")
            } else {
                EmptyView()
            }
        }
    
            .navigationTitle(navigationTitle)
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test")
    } detail: {
        ZStack {
            Text("Test")
            XCDynamicTitle()
        }
        .environment( \.mainViewCont, MainViewCont.preview)
    }
}
 
