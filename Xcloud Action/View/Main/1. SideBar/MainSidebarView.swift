import SwiftUI

struct  MainSidebarView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.mainViewCont) private var mainViewCont
    @Environment(\.modelContext) private var modelContext
   
    @State var localizedError: Swift.Error?
    
    var body: some View {
 
        @Bindable var mainViewCont = mainViewCont
    
         List(selection: $mainViewCont.sideBarPathSelection) {
            let projects = mainViewCont.projects
            let shwoProjectSection = !projects.isEmpty
             
            ForEach(Experience.sidebarItems) {
                Label($0.localizedName , systemImage: $0.imageName).tag($0.rawValue)
            } 
             
             if shwoProjectSection {
                
                 Section("Projects") {
                     OutlineGroup( mainViewCont.sidebarMenu, children: \.children) { tree in
                         if let xcworkflow =  tree.xcworkflow {
                             ProjectCellView(isLocked:  xcworkflow.isLocked  ,
                                             name: xcworkflow.name,
                                             localizedError: $localizedError,
                                             projectlocalizedError:  xcworkflow.localizedError,
                                             showFetchingIndicator: xcworkflow.showFetchingIndicator,
                                             image: xcworkflow.image,
                                             hasError: xcworkflow.hasError,
                                             status: xcworkflow.runStatus)
                         .onTapGesture { 
                                 mainViewCont.sideBarPathSelection = xcworkflow.id
                                 mainViewCont.workflowSelection = xcworkflow.id 
                         }
                      
                         } else if let project =  tree.xcproject {
                             ProjectCellView(isLocked: project.isLocked,
                                             name: project.name,
                                             localizedError: $localizedError,
                                             projectlocalizedError:  project.localizedError,
                                             showFetchingIndicator: project.showFetchingIndicator,
                                             image: project.image,
                                             hasError: project.hasError,
                                             status: project.projectStatus)
                             .onTapGesture {
                           
                                     mainViewCont.sideBarPathSelection = project.id
                             }
                             
                             .lineLimit(1)
                             .contextMenu {
                                 Button {   if let url = project.link {  openURL(url)   }    } label: {
                                    Label("Show Project Online", systemImage: Image.XCImageName_LinkWeb)
                                 }
                                 Button {
                                     print("Refetch \(project.path)")
                                     mainViewCont.fetchServerProject(project.path)
                                 } label: {
                                     Label("Refetch", systemImage: Image.XCImageName_REFRESH)
                                 }
                                 
                                 Button {
                                     print("Remove\(project.path)")
                                     mainViewCont.removeServerProject(project.path)
                                     
                                 } label: {
                                     Label("Remove Project", systemImage: Image.XCImageName_REMOVE)
                                 }
                     }
                          //   .allowsHitTesting(isLocked)
                         }
                            
                     }
                 }
             }
           
        }
          
        .listStyle(SidebarListStyle())
        .safeAreaInset(edge: .bottom, content: {
            XCSidebarAddProjectCellView()
        })
        .toolbar {XCToolBarAddProject()}
         .navigationSplitViewColumnWidth(min: 250, ideal: 250)
        .listStyle(SidebarListStyle())
        .errorAlert(error: $localizedError) 
    }
}
 
#Preview {
    NavigationSplitView {
        MainSidebarView()
    } detail: {
        Text("Demo")
    }

    .frame(width: 800)
        .environment( \.mainViewCont, MainViewCont.preview)
}

/*
#Preview {
    SidebarCollum(mainMenu: .constant(.home), mainCon: .constant(MainCon()) )
}
*/

enum MenuItem: Identifiable, Hashable , CustomStringConvertible {
    var description: String {id}
    
    case home
    case workflows
    case runs
    case run(run: XCRun)
    case workflow(project: XCProject, workflow: XCWorkflow)
    case project(project: XCProject, workflow: [XCWorkflow] )
    
    var id: String {
        switch(self) {
        case .home: "Home"
        case .workflows: "Workflows"
        case .runs: "Runs"
        case .workflow(project:  _ , workflow: let workflow): workflow.id
        case .project(project: let project, workflow: _):   project.id
        case .run(run: let run):   run.id
        }
    }
    
    var systemImage: String {
        switch(self) {
        case .home: Image.XCImageName_Home
        case .workflows: Image.XCImageName_Workflow
        case .runs: Image.XCImageName_Run
        default: Image.XCImageName_Home
        }
    }
    
    static let defaultSidebarValues :  [MenuItem] = [.home, .workflows, .runs]
    
    var children: [MenuItem]? {
        switch(self) {
        case .project(project: let project, workflow: let workflow):
            workflow.isEmpty ? nil :  workflow.sorted(using: [  KeyPathComparator(\.name)   ]).map {.workflow(project: project, workflow:$0)}
        default: nil
        }
        
    }
    
    var xcproject: XCProject? {
        switch self {
        case .project(project: let project, workflow: _):
            return project
        case .workflow(project: let project, workflow: _ ):
            return project
        default: return nil
        }
    }
    
    var xcworkflow: XCWorkflow? {
        switch self {
        case .workflow(project: _ , workflow: let workflow):
            return workflow
       
        default: return nil
        }
    }
    
    var xcrun: XCRun? {
        switch self {
        case .run(run: let run): return run
        default: return nil
        }
    }
    
    static func == (lhs: MenuItem, rhs: MenuItem) -> Bool {
        return lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
 
