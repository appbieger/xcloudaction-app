//
//  MainViewWorkflows.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 11.09.23.
//

import SwiftUI

struct MainViewWorkflows: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    @State var localizedError: Swift.Error?
    
    var body: some View {
        // let _ = Self._printChanges()
        @Bindable var mainViewCont = mainViewCont
        ZStack {
            let data = mainViewCont.sortedWorkflows
      
            XCDynamicTitle()
            
            if data.count > 0 {
                if mainViewCont.showAllWorkflows {
                    Table(of: XCWorkflow.self  , selection: $mainViewCont.workflowSelection , sortOrder: $mainViewCont.sortOrderWorkflow) {
                        TableColumn("Workflow", value: \.breadcrumps) { pro in
                            Label {
                                HStack {
                                    Text(pro.breadcrumps).foregroundColor(pro.isLocked ? Color.secondary : Color.primary)
                                    Spacer()
                                    Button(" ", systemImage: Image.XCImageName_ERROR, action: {
                                        localizedError = pro.localizedError
                                    })
                                    .buttonStyle(.borderless)
                                    .opacity(pro.hasError ? 1.0 : 0.0)
                                    if pro.runStatus == .RUN {
                                        if pro.canShwoProgress {
                                            XCDetailCell_Duartion_isRunning_Circle(runEndExpected: pro.runEndExpected ?? Date.now, runDurationExpected: pro.runDurationExpected ?? 0)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                            }
                        icon: {
                            XCCachedAsyncImage(imageUrl: pro.image, systemName: Image.XCImageName_Project , asCircle: false)
                                .frame(width: 15, height: 15)
                        }
                        }
                        TableColumn("" , value: \.runStatus) {  pro in
                            if pro.isLocked {
                                Image(systemName: Image.XCImageName_Store)
                            } else {
                                XCDetailCell_StatusIcon(modelStatus: pro.runStatus)
                            }
                        }
                        .width(min: 15, ideal: 15, max: 15)
                    } rows: {
                        ForEach( data ) { workflow in
                            TableRow(workflow)
                                .contextMenu {
                                    Button {   if let url = workflow.link {  openURL(url)   }    } label: {
                                        Label("Show Online", systemImage: Image.XCImageName_LinkWeb)
                                    }
                                }
                        }
                        
                    }
                } else {
                    Table(of: XCWorkflow.self  , selection: $mainViewCont.workflowSelection , sortOrder: $mainViewCont.sortOrderWorkflow) {
                        
                        TableColumn("Workflow", value: \.breadcrumps) { pro in
                           
                            HStack {
                                Text(pro.name).foregroundColor(pro.isLocked ? Color.secondary : Color.primary)
                                Spacer()
                                if pro.showFetchingIndicator {
                                    ProgressView()
                                        .controlSize(.small)
                                }
                                if pro.runStatus == .RUN {
                                    if pro.canShwoProgress {
                                        XCDetailCell_Duartion_isRunning_Circle(runEndExpected: pro.runEndExpected  , runDurationExpected: pro.runDurationExpected  )
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                        TableColumn("" , value: \.runStatus) {  pro in 
                            if pro.isLocked {
                                Image(systemName: Image.XCImageName_Store)
                            } else {
                                XCDetailCell_StatusIcon(modelStatus: pro.runStatus)
                            }
                        }
                        .width(min: 15, ideal: 15, max: 15)
                    } rows: {
                        ForEach( data ) { workflow in
                            TableRow(workflow)
                                .contextMenu {
                                    Button {   if let url = workflow.link {  openURL(url)   }    } label: {
                                        Label("Show Online", systemImage: Image.XCImageName_LinkWeb)
                                    }
                                }
                        }
                    }
                }
            } else { ContentUnavailableView(   "No Workflow"   , systemImage: ""   ) .scaleEffect(0.6)  }
        }
        .onChange(of: mainViewCont.sortOrderWorkflow, { _, newValue in
            mainViewCont.sortOrderWorkflow = newValue
        })
        .toolbar {   Spacer() }
        .tableStyle(.inset(alternatesRowBackgrounds: false))
        .navigationSplitViewColumnWidth(mainViewCont.navigationSplitViewColumnWidth)
        .errorAlert(error: $localizedError)
        
    }
}

#Preview {
    NavigationSplitView {
        MainSidebarView()
    } detail: {
        MainViewWorkflows()
        
    }
    .environment( \.mainViewCont, MainViewCont.preview)
}
