//
//  MainViewRuns.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 11.09.23.
//

import SwiftUI

struct MainViewRuns: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    @Environment(\.openURL) private var openURL
    
    @SceneStorage("BugReportTableConfig")   private var columnCustomization: TableColumnCustomization<XCRun>
    
    let timer = Timer.publish(every: 60, tolerance: 5.5, on: .main, in: .common).autoconnect()
    let timerSecount = Timer.publish(every: 3 , tolerance: 0.3, on: .main, in: .common).autoconnect()
    
    @State var currentDate = Date.now
    @State var currentDateSec: Date = Date.now
    
    var shwoHead: Bool {
        !mainViewCont.isRuns
    }
    
    var body: some View {
        @Bindable var mainViewCont = mainViewCont
        ZStack {
            let data = mainViewCont.sortedRuns
            let isRuns = mainViewCont.isRuns
            let isHome = mainViewCont.isHome
            let isStore = mainViewCont.isStore
            let isRunDetails = !(isStore || isHome || isHome  )
            let isLockedWorkflow = !mainViewCont.isPro
            
            Home().opacity(isHome ? 1.0 : 0.0)
            StoreView() .opacity(isStore ? 1.0 : 0.0)
            
            ZStack {
                ZStack {
                    VStack(  spacing: 0.0) {
                        if shwoHead {
                            if let  selecedWorkflow = mainViewCont.selecedWorkflow {
                                MainViewRunsHeader(workflow: selecedWorkflow )
                            }
                            Divider()
                        }
                        if data.count > 0 {
                            VStack(spacing:0) {
                                let isLocked = !mainViewCont.isPro
                                
                                Table(of: XCRun.self , selection: $mainViewCont.runSelection, sortOrder: $mainViewCont.sortOrderRun, columnCustomization: $columnCustomization   ) {
                                    TableColumn("Workflow", value: \.name) { run in
                                        Label {  HStack {  Text(run.breadcrumps)    }
                                        }
                                    icon: {
                                        XCCachedAsyncImage(imageUrl: run.projectImage, systemName: Image.XCImageName_Project , asCircle: false)
                                            .frame(width: 15, height: 15)
                                    }
                                    }
                                    .customizationID("Workflow")
                                    .defaultVisibility(isRuns ? .visible : .hidden)
                                    
                                    TableColumn("Name", value: \.name) {
                                        Text($0.name)
                                    }
                                    .customizationID("Name")
                                    .defaultVisibility(isRuns ?  .hidden : .visible )
                                    
                                    TableColumn("Run", value: \.runNumber) {
                                        XCDetailCell_Run(runNumber: $0.runNumber  )
                                            .foregroundColor(.secondary)
                                    }.width(min: 80, ideal: 80, max: 80)
                                        .customizationID("Run")
                                    TableColumn("" , value: \.runStatus) {
                                        XCDetailCell_StatusIcon(modelStatus: $0.runStatus)
                                    }
                                    .width(min: 15, ideal: 15, max: 15)
                                    .customizationID("Status")
                                    
                                    TableColumn("Branche", value: \.brancheName) {
                                        XCDetailCell_Branche(brancheName: $0.brancheName  )
                                            .foregroundColor(.secondary)
                                    } .customizationID("Branche")
                                    
                                    TableColumn("Commit" , value: \.commitMessage ) {
                                        XCDetailCell_Commit(commitActorUserImageUrl: $0.commitActorUserImageUrl,  commitMessage: $0.commitMessage)
                                            .foregroundColor(.secondary)
                                    }  .customizationID("Commit")
                                    
                                    TableColumn("Duration", value: \.duration) {
                                        if $0.isRunning {
                                            XCDetailCell_Duartion_Live(startDate: $0.start, currentDateSec: currentDateSec)
                                                .foregroundColor(.secondary)
                                        } else {
                                            XCDetailCell_Duartion_isNotRunning(duration: $0.duration)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .width(ideal: 70)
                                    .customizationID("Duration")
                                    TableColumn("Date", value: \.date) {
                                        XCDetailCell_Date(date: $0.date, currentDate: currentDate)
                                            .foregroundColor(.secondary)
                                 //           .background(Color.random)
                                    }
                                    .width(100)
                                    .customizationID("Date")
                                } rows: {
                                    ForEach(data  ) { run in
                                        TableRow(run)
                                            .contextMenu {
                                                Button( "Show Run Online", systemImage: Image.XCImageName_LinkWeb , action: {   if let url = run.link {  openURL(url)   }    })
                                                Button {
                                                    mainViewCont.showRunDetails(run.path)
                                                    mainViewCont.shwoInspectorView = true
                                                } label: {
                                                    Label("Details", systemImage: Image.XCImageName_LinkWeb)
                                                }
                                            } 
                                    }
                                }
                                
                                .scrollDisabled(isLocked)
                                .navigationSubtitle(subTitle(data.count))
                                .onChange(of: mainViewCont.sortOrderRun, { _, newValue in  mainViewCont.sortOrderRun = newValue
                                })
                                .frame( height:  isLocked ? 130 : nil)
                                if isLocked {
                                    VStack(spacing: 0) {
                                        Divider()
                                        StoreView()
                                    }
                                } 
                            }
                        } else {
                            Spacer()
                            
                            ContentUnavailableView("No Run", systemImage: "") .scaleEffect(0.6)
                            Spacer()
                        }
                    }
                }
                StoreView().opacity(isLockedWorkflow ? 1.0 : 0.0)
            }.opacity(isRunDetails ? 1.0 : 0.0)
        }
        .inspector(isPresented:$mainViewCont.shwoInspectorView , content: {
            InspectorView( )
        })
        .toolbar {
            XCToolBarStatus()
            XCToolBarFailedWorkflows()
            XCToolBarOpenProject()
            XCToolBarRefresh()
            XCToolBarAccount()
            XCToolBarInspector()
        }
       
        .onReceive(timer) { _ in  updateDate() }
        .onReceive(timerSecount, perform: { _ in updateDateSec()  })
    }
    
    func subTitle(_ runCount: Int) -> LocalizedStringKey {
        "^[\(runCount) Run](inflect:true)"
    }
    
    func updateDate() {
        self.currentDate = Date()
    }
    
    func updateDateSec() {
        self.currentDateSec = Date()
        self.currentDate = Date()
    }
}

#Preview {
    NavigationSplitView {
        MainSidebarView()
    } detail: {
        MainViewRuns()
    }
    .environment( \.mainViewCont, MainViewCont.preview)
}
