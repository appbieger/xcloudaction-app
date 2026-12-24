import SwiftUI
import SwiftData

struct AddProjectSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    @Environment(\.dismiss) private var dismiss
    @State private var shwowAddByURLSheet: Bool = false
    
    var body: some View {
        NavigationStack {
            if mainViewCont.needAccount {
                NeedAccountView()
            } else {
                VStack {
                    VStack(alignment: .center) {
                        HStack {
                            Text("Projects")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .lineLimit(2, reservesSpace: true)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.8)
                                .padding()
                            Spacer()
                            
                            Button("Add Project", systemImage: "plus", action: {shwowAddByURLSheet.toggle()})
                                .buttonStyle(.borderedProminent)
                                .foregroundColor(.blue)
                                .padding(.horizontal, 14)
                                .padding(.bottom, 14)
                                .padding(.top, 2)
                                .sheet(isPresented: $shwowAddByURLSheet, onDismiss: {  }, content: {
                                    AddProjectByURL()
                                })
                        }
                      
                        AddProject()
                    }
                    Spacer()
                }
            }
        }
        .frame(width: 1000, height: 800)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Ok") {  okAction()  }.frame(minWidth: XCMinButtonWith)
            }
        }
    }
    func okAction() {
        fetchAllProjects()
        dismiss()
    }
    
    func fetchAllProjects( ) {
        mainViewCont.fetchAllServerProjects()
    }
}

#Preview {
    AddProjectSheet()
}

struct AddProjectItems: Hashable, Identifiable, Equatable {
    var id: String {
        path
    }
    let name: String
    let path: String
    let link: URL
    let image: URL?
    let isPartOfApp: Int
    let workflows: Int
    let accountName: String
    let accountPath: String
    let serverId: String
    
    static var preview: AddProjectItems {
        AddProjectItems(name: "flutter/flutter", path: "", link: URL.flutter(), image: URL.flutterImage(), isPartOfApp: -1, workflows: 21, accountName: XCServerAccount.preview1.wrappedName, accountPath: XCServerAccount.preview1.path, serverId: "flutter")
    }
    
}

struct AddProject: View { 
  
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    
    var didRemoteChange = NotificationCenter.default.publisher(for: .NSPersistentStoreRemoteChange).receive(on: RunLoop.main)
    
    @Query(sort: \XCProject.name)
    private var appProjects: [XCProject]
    @Query(sort: \XCServerAccount.name)
    private var appAccounts: [XCServerAccount]
    
    var  data:  [AddProjectItems] {
        let appPaths = appProjectsPaths
       var ret =
            appProjects.map {
                AddProjectItems(name: $0.name, path:  $0.path, link: $0.link ?? URL.gitHubURL(), image: $0.image, isPartOfApp: pathIsPartOfApp($0.path, appPaths), workflows: $0.workflows.count , accountName: $0.account?.name ?? "--", accountPath: $0.account?.path ?? "", serverId: $0.serverId)
            }
       
      let   accret =    appAccounts.flatMap { account in
                account.repos.map { repo in
                    AddProjectItems(name: repo.name, path: repo.path, link: repo.link ?? URL.gitHubURL(), image: repo.image, isPartOfApp: pathIsPartOfApp(repo.path, appPaths) , workflows: 0 , accountName: account.wrappedName  , accountPath:  account.path  , serverId: repo.serverId)
                }
            }
        
        ret.append(contentsOf: accret.filter {  pathIsPartOfApp($0.path, appPaths ) == 0 })
    return ret
    }
    
    var appProjectsPaths:[String] {
        appProjects.map {$0.path}
    }
    
    func pathIsPartOfApp(_ path:String, _ appProjectsPaths:[String]) -> Int {
         (appProjects.first { path1 in   path1.path == path  } == nil) ? 0 : 1
    }
    
    @State private var sortOrder = [
        KeyPathComparator(\AddProjectItems.name),
        KeyPathComparator(\AddProjectItems.accountName) ,
        KeyPathComparator(\AddProjectItems.workflows)  ,
        KeyPathComparator(\AddProjectItems.isPartOfApp)   ]
    
    private var dataSorted: [AddProjectItems] {
        data.sorted(using: sortOrder) 
    }
    
    @State private var projectSelection: String?
   
    @State private var search: String  = ""
      
    var body: some View {
        
        Table(dataSorted , selection: $projectSelection , sortOrder: $sortOrder) {
            TableColumn("Name"  , value: \.name) { val in
                Label {
                    HStack {
                        Text(val.name )
                        Spacer()
                        Link(destination: val.link) {
                            Label("", systemImage: Image.XCImageName_LinkWeb)
                        }
                    }
                } icon: {
                    XCCachedAsyncImage(imageUrl: val.image, systemName: Image.XCImageName_Project , asCircle: false) .frame(width: 20, height: 20)
                }
            }
            
            TableColumn("Workflows" , value: \.workflows ) { val in
                switch val.workflows {
                case -1:  Text( "--")
                case 0:  Text( "--")
                default : Text( "\(val.workflows )")
                }
            }.width(  max: 70)
            
            TableColumn("Account" , value: \.accountName) { val in
                Text(val.accountName)
            }.width(  max: 70)
            
            TableColumn("Action" , value: \.isPartOfApp) { val in
                if val.isPartOfApp == 1 {
                    Button {  removeProject(val.path)  } label: {  Text("Remove")
                    }
                } else {
                    Button {  addProject(val )  } label: {  Text("Add")
                    }
                }
            }.width(  max: 60)
                .alignment(.trailing)
              
        }
        .onChange(of: sortOrder, { _, newValue in
            sortOrder = newValue
        })
    
        .onAppear {  mainViewCont.fetchServerProjectsOfAccounts(appAccounts.map {$0.path})  }
    }
    
    var columns: [GridItem] {
        [ GridItem(.adaptive(minimum: 250)) ]
    }
    
    func addProject(_ project: AddProjectItems) {
        mainViewCont.addProject(project)
    }
    
    func removeProject(_ projectPaht: String) {
        mainViewCont.removeProject(projectPaht)
    }
}

struct ContinueButton: View {
    var action: () -> Void
    var body: some View {
        Button("Continue", action: action)
            #if os(macOS)
            .buttonStyle(.borderedProminent)
            #else
            .buttonStyle(ContinueButtonStyle())
            #endif
    }
}

struct BlueButtonStyle: ButtonStyle {

  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
        .font(.headline)
        .frame(maxWidth: 60, maxHeight: 50, alignment: .center)
        .contentShape(Rectangle())
        .foregroundColor(configuration.isPressed ? Color.white.opacity(0.5) : Color.white)
        .background(configuration.isPressed ? Color.blue.opacity(0.5) : Color.blue)
  }
}
