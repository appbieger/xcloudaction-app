// swiftlint:disable file_length

import SwiftUI
import Combine
import SwiftData

enum AppStorageKeys: String {
    case shwoWellcomeSheet
    case shwoInspectorView
    case showMenuBarExtra
}

enum XCQueryParameter: String {
    case type
    case token
    case projectUrls
    case serverid
}

@Observable
class MainViewCont {
    var modelContext: ModelContext?
    
 static   let storeGroupID = "21391011"
    
    let networkMonitor = NetworkMonitor()
    let throttlerRuns = Throttler(minimumDelay: 0.5, maximumDelay: 1.0)
    let throttlerWorkflows = Throttler(minimumDelay: 0.5, maximumDelay: 1.0)
    let throttlerProjects = Throttler(minimumDelay: 0.5, maximumDelay: 1.0)
    
    var needConfig: Bool {  projects.isEmpty   }
    var needAccount: Bool {  accounts.isEmpty ? true : (accounts.first(where: {$0.canFetchAccount}) == nil) }
    var isOnline : Bool {networkMonitor.isConnected}
    var isSyncing : Bool {false}

    var exportedString :String = ""
    
    var showAllRuns: Bool { sideBarPathAsExperience == .run}
    var showAllWorkflows: Bool { sideBarPathAsExperience == .workflows }
    
    var workflowSelection: String?
    var runSelection: String?
    
    //  var shwoWellcomeSheet = false
    var shwoProjectSheet = false
    var shwoAccountSheet = false
    var shwoStoreSheet = false
    
    var shwoFileImporter = false
    var shwoFileExporter = false
    
    var showMenuBarExtraMenuPresented = false
    
    var accounts: [XCServerAccount] = []
    var projects: [XCProject] = []
    var workflows: [XCWorkflow] = []
    var runs: [XCRun] = []
    
    var isHome: Bool {sideBarPathAsExperience == .home }
    var isWorkflows: Bool {sideBarPathAsExperience == .workflows }
    var isRuns: Bool {sideBarPathAsExperience == .run  }
    var isStore: Bool {sideBarPathAsExperience == .store  }
    
    var selecedProject: XCProject? {projects.first {  $0.path == sideBarPathSelection } }
    /// Project of the sidebar selection, also when one of its workflows is selected there.
    var sidebarProject: XCProject? {
        guard let path = sideBarPathSelection else { return nil }
        return projects.first { $0.path == path || $0.hasChildWithPath(path) }
    }
    var selecedWorkflow: XCWorkflow? { workflows.first {  $0.path == workflowSelection } }
    var selecedRun: XCRun? {  sortedRuns.first {  $0.path == runSelection }  }
    
    var menuIcon: String {
        if hasRunningProjects {
            return "x.running"
        }
        
        if hasfaildProjects {
            return "x.fail"
        }
        return "x"
    }
    // xcloudaction://addaccount?type=github&token=gho_exampleToken&projectUrls=["https://github.com/flutter/flutter","https://github.com/microsoft/vscode","https://github.com/airbnb/javascript"]
    func handle(url: URL) async {
        guard let queryParameters = url.queryParameters else { return }
        guard let type =  queryParameters[XCQueryParameter.type.rawValue] else { return  }
        guard let token =  queryParameters[XCQueryParameter.token.rawValue] else { return  }
        
        print(type)
  //     print(projectUrls)
        
        let acc = XCServerAccount(timestamp: Date.now, name: "", path: UUID().uuidString)
        acc.accessToken = token
        
        if  let serverid =  queryParameters[XCQueryParameter.serverid.rawValue] {
            acc.serverId = serverid
            print(serverid)
        }
        
            acc.serverType = .GITHUB
        
        modelContext?.insert(acc)
        try? modelContext?.save() // GitHubFetcher looks the account up in its own context
       
        _ = fetchServerAccount()
      
        if let projectUrls =  queryParameters[XCQueryParameter.projectUrls.rawValue] {
            if let data = projectUrls.data(using: .utf8) {
            do {
                    let value = try JSONDecoder().decode([String].self, from: data)
                
                for item in value {
                    if let url = URL(string: item) {
                        try await  addGithHubProject(token: acc.accessToken ?? "", url: url, accountPath: acc.path, accountName: acc.wrappedName)
                    }
                    
                }
                print(value)
            } catch {
                print(error)
            }
            }
        }
 
        fetch(bypassThrottler: true)
    }

    /// Adds the offline demo account with its sample projects and loads them right away.
    func startDemo() async {
        await handle(url: XConnectorDemo.deepLink)
        fetchAllServerProjects()
    }
    
    /// Nur im Speicher: `subscriptionStatusTask` setzt den Wert bei jedem Start aus StoreKit,
    /// damit er sich nicht per `defaults write` freischalten lässt.
    var isPro = false
    
    var showMenuBarExtra: Bool {
        get {
            access(keyPath: \.showMenuBarExtra)
            return !UserDefaults.standard.bool(forKey: AppStorageKeys.showMenuBarExtra.rawValue)
        }
        
        set {
            withMutation(keyPath: \.showMenuBarExtra) {
                UserDefaults.standard.setValue(!newValue, forKey: AppStorageKeys.showMenuBarExtra.rawValue)
            }
        }
    }
    
    var showStoreButton: Bool { !isPro }
    func lockedContentIsSelected() {   sideBarPathAsExperience = .store  }
    
    var shwoWellcomeSheet: Bool {
        get {
            access(keyPath: \.shwoWellcomeSheet)
            return !UserDefaults.standard.bool(forKey: AppStorageKeys.shwoWellcomeSheet.rawValue)
        }
        
        set {
            withMutation(keyPath: \.shwoWellcomeSheet) {
                UserDefaults.standard.setValue(!newValue, forKey: AppStorageKeys.shwoWellcomeSheet.rawValue)
            }
        }
    }
    
    var shwoInspectorView: Bool {
        get {
            access(keyPath: \.shwoInspectorView)
            return UserDefaults.standard.bool(forKey: AppStorageKeys.shwoInspectorView.rawValue)
        }
        
        set {
            withMutation(keyPath: \.shwoInspectorView) {
                UserDefaults.standard.setValue(newValue, forKey: AppStorageKeys.shwoInspectorView.rawValue)
            }
        }
    }
    
    var sideBarPathSelection: String? {
        didSet {
            if showAllRuns == false {
                workflowSelection = selecedProject?.workflows.first?.path
            }
        }
    }
    var sideBarPathAsExperience: Experience? {
        get {  Experience(rawValue: sideBarPathSelection ?? "") }
        set { sideBarPathSelection = newValue?.rawValue}
    }
    
    var appConnectionState: XCAppConnectionState {
        if  isOnline {
            if isSyncing {
                return .SNYCING
            } else {
                return .ONLINE
            }
        } else {
            return .OFFLNINE
        }
    }
   
    /*
    func isProjectLocked( project: XCProject?  , isPro: Bool) -> Bool {
        guard   let project = project   else { return true }
        guard   isPro == false  else { return false }
        return ( projects.firstIndex(of: project) ?? 0 ) >= Store.freeProjects
    }
    
    func isWorkflowLocked( workflow: XCWorkflow , workflows: [XCWorkflow] , isPro: Bool) -> Bool {
        guard   isPro == false  else { return false }
        return ( workflows.sorted(using: [  KeyPathComparator(\.name)   ]) .firstIndex(of: workflow) ?? 0 ) >= Store.freeWorkflows
    }
    
    func isWorkflowLocked( run: XCRun , runs: [XCRun], isPro: Bool ) -> Bool {
        guard   isPro == false  else { return false }
        return ( runs.firstIndex(of: run) ?? 0 ) >= Store.freeRuns
    }
     */
    // swiftlint:disable:next identifier_name
    var workflowSelectionIsNotPartOfSelecedProject: Bool { selecedProject?.workflows.first(where: { $0.path == self.workflowSelection }) == nil }
    
    var navigationSplitViewColumnWidth: Double { (isHome || isRuns || isStore) ? 0.0 : 300.0 }
    
    var filteredWorkflows: [XCWorkflow] {  selecedProject?.workflows ?? workflows  }
    var sortedWorkflows: [XCWorkflow] {filteredWorkflows.sorted(using: sortOrderWorkflow) }
    var sortedRuns: [XCRun] { 
        showAllRuns ?   runs.sorted(using: sortOrderRun) : selecedWorkflow?.runs.sorted(using: sortOrderRun) ?? []
    }
    
    func selectFistWokflowInSelectedProject() {  self.workflowSelection = sortedWorkflows.first?.path }
    
    var faildWorkflows: [XCWorkflow] {
        workflows.filter {$0.runStatus == .ERROR}
    }
    
    var runningProjects: [XCProject] {
        projects.filter {$0.projectStatus == .RUN}
    }
    
    var hasfaildWorkflows: Bool {
        faildWorkflows.count >  0
    }
    
    var hasfaildProjects: Bool {
        hasfaildWorkflows
    }
    
    var hasRunningProjects: Bool {
        runningProjects.count >  0
    }
    
    func showFailedWorkflows() { 
        sideBarPathSelection = Experience.workflows.rawValue
        workflowSelection = faildWorkflows.first?.path
        
    }
 /*
    var isSelectedProjectLocked: Bool {
        guard let selecedProject = selecedProject else { return false }
        return isProjectLocked(project: selecedProject, isPro: isPro)
    }
    
    var isSelectedWorkflowLocked: Bool {
        guard isSelectedProjectLocked == false else { return true }
        guard let selecedWorkflow = selecedWorkflow else { return false }
        return isWorkflowLocked(workflow: selecedWorkflow, workflows: sortedWorkflows, isPro: isPro)
    }
   */
    var lastFetchCount = 0
    var showLoadingIndicator : Bool { lastFetchCount == 0  }
    
    var sortOrderWorkflow = [
        KeyPathComparator(\XCWorkflow.breadcrumps, order: .reverse),
        KeyPathComparator(\XCWorkflow.runStatus, order: .reverse)   ]
    
    var sortOrderRun = [
        KeyPathComparator(\XCRun.date, order: .reverse),
        KeyPathComparator(\XCRun.runNumber) ,
        KeyPathComparator(\XCRun.runStatus) ,
        KeyPathComparator(\XCRun.name) ,
        KeyPathComparator(\XCRun.brancheName) ,
        KeyPathComparator(\XCRun.commitMessage) ,
        KeyPathComparator(\XCRun.duration)   ]
    
    func fetch(bypassThrottler: Bool = false) {
        if bypassThrottler {
            fetchData()
        } else {
            throttlerProjects.throttle {
                self.fetchData()
            }
        }
       
    }
    func fetchData() {
            self.accounts = self.fetchAccounts()
            self.runs = self.fetchRuns()
            self.workflows = self.fetchWorkflows()
            self.projects = self.fetchProjects()
            self.lastFetchCount += 1 
       
    }
                   
                   func fetchAccounts(fetchLimit: Int? = 100) -> [XCServerAccount] {
                       
                       let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
                           $0.path != ""
                       }
                       var fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
                       fetchDescriptor.fetchLimit = fetchLimit
                  
                       do {
                           if  let accountModel = try  modelContext?.fetch(fetchDescriptor) {
                               return  accountModel
                           }
                       } catch {
                           print(error)
                       }
                       return []
                   }
    
    func fetchRuns(fetchLimit: Int? = 100) -> [XCRun] {
        
        let fetchPredicate : Predicate<XCRun> = #Predicate {
            $0.path != ""
        }
        var fetchDescriptor : FetchDescriptor<XCRun> =  FetchDescriptor<XCRun>(  predicate: fetchPredicate   )
        fetchDescriptor.fetchLimit = fetchLimit
        fetchDescriptor.sortBy =  [SortDescriptor(\XCRun.date, order: .reverse)]
        do {
            if  let accountModel = try  modelContext?.fetch(fetchDescriptor) {
                return  accountModel
            }
        } catch {
            print(error)
        }
        return []
    }
    
    func fetchServerAccount() -> [XCServerAccount] {
        
        let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
            $0.path != ""
        }
        let fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
        
        do {
            if  let accountModel = try  modelContext?.fetch(fetchDescriptor) {
                return  accountModel
            }
        } catch {
            print(error)
        }
        return []
    }
    
    func fetchProjects() -> [XCProject] {
        
        let fetchPredicate : Predicate<XCProject> = #Predicate {
            $0.path != ""
        }
        let fetchDescriptor : FetchDescriptor<XCProject> =  FetchDescriptor<XCProject>(  predicate: fetchPredicate   )
        
        do {
            if  let accountModel = try  modelContext?.fetch(fetchDescriptor) {
                return  accountModel
            }
        } catch {
            print(error)
        }
        return []
    }
    
    func fetchWorkflows() -> [XCWorkflow] { 
        let fetchPredicate : Predicate<XCWorkflow> = #Predicate {
            $0.path != ""
        }
        let fetchDescriptor : FetchDescriptor<XCWorkflow> =  FetchDescriptor<XCWorkflow>(  predicate: fetchPredicate   )
        do {
            if  let accountModel = try  modelContext?.fetch(fetchDescriptor) {
                return accountModel
            }
        } catch {
            print(error)
        }
        return []
    }
    
    func showRunDetails(_ path: String) {
        runSelection = path
    }
    
    static var preview: MainViewCont {
        let model =  MainViewCont()
        model.runs = [XCRun.preview1, XCRun.preview2, XCRun.preview3]
        model.workflows = [XCWorkflow.preview1, XCWorkflow.preview2, XCWorkflow.preview3]
        model.projects = [XCProject.preview1, XCProject.preview2 ]
        model.accounts = [XCServerAccount.preview1, XCServerAccount.preview2 ]
        return model
    }
    
    func reset(    modelContext: ModelContext) {
        resetData(modelContext)
        resetConfig()
    }
    func resetData(_  modelContext: ModelContext) {
        do {
            /*    let fetchPredicate : Predicate<XCProject> = #Predicate {
             $0.path != ""
             }
             */
            try modelContext.delete(model: XCProject.self)
            try modelContext.delete(model: XCServerAccount.self)
            // try modelContext?.delete(model: XCProject.self, where: fetchPredicate, includeSubclasses: false)
            try modelContext.save()
        } catch {
            print(error)
        }
        
    }
    
    func resetConfig() {
        shwoWellcomeSheet = true
        shwoInspectorView = false
    }
}

extension MainViewCont {
    var sidebarMenu: [MenuItem] {
        projects.map { pro in
            MenuItem.project(project: pro, workflow: pro.workflows)
        }
    }
    
    func fetchServerProject(_  projectPath: String) {
        if let container = modelContext?.container {
            Task.detached {
                do {
                    let fetcher =  GitHubFetcher(container: container)
                    _ = try await  fetcher.fetch(projectPath)
                } catch {
                    print(error)
                }
            }
        }
    }
    
    func removeServerProject(_  projectPath: String) {
        if let container = modelContext?.container {
            Task.detached {
                do {
                    let fetcher =  GitHubFetcher(container: container)
                    _ = try await  fetcher.removeProject(projectPath)
                } catch {
                    print(error)
                }
            }
        }
    }
    
    func fetchAllServerProjects() {
        if let container = modelContext?.container {
            Task.detached {
                let fatcher = GitHubFetcher(container: container )
                await fatcher.fetchAllProjects()
            }
        }
    }
    
    func fetchServerProjectsOfAccounts(_ accountPaths: [String]) {
        if let container = modelContext?.container {
            for accountPath in accountPaths {
                Task.detached {
                    do {
                        let fetcher =  GitHubFetcher(container: container)
                        _ = try await  fetcher.updateAccountRepoInfos(accountPath)
                    } catch {
                        print(error)
                    }
                }
            }
        }
    }
    
    func addProject(_ project: AddProjectItems) {
        if let container = modelContext?.container {
            print("Add \(project.path)")
            Task.detached {
                do {
                    let fetcher =  GitHubFetcher(container: container)
                    _ = try await  fetcher.addProject(project)
                } catch {
                    print(error)
                }
            }
        }
    }
    
    func removeProject(_ projectPaht: String) {
        if let container = modelContext?.container {
            print("Remove \(projectPaht)")
            Task.detached {
                do {
                    let fetcher =  GitHubFetcher(container: container)
                    _ = try await  fetcher.removeProject(projectPaht)
                } catch {
                    print(error)
                }
            }
        }
    }
    
// xcloudaction://addaccount?type=github&token=gho_exampleToken&projectUrls=["https://github.com/flutter/flutter","https://github.com/microsoft/vscode","https://github.com/airbnb/javascript"]
    func addGithHubProject(token: String, url: URL, accountPath: String, accountName: String  ) async throws {
        guard let modelContext = modelContext else {return}
        
        if let projectId = url.gitHubProjectName() {
            if let projectInfo = try await XCConnectorGithub.fetchProjectInfo(token: token  , projectId:  projectId  ) {
                let projectPath = accountPath.appending(projectId  )
                 let  project = AddProjectItems(name: projectInfo.name ?? "",
                                              path: projectPath,
                                              link: projectInfo.htmlUrl,
                                              image: projectInfo.avatarURL,
                                              isPartOfApp: -1,
                                              workflows: -1,
                                              accountName: accountName   ,
                                              accountPath: accountPath,
                                              serverId: projectInfo.projectId ?? "")
                
                do {
                    let fetcher =  GitHubFetcher(container: modelContext.container)
                    _ = try await  fetcher.addProject(project)
                } catch {
                    print(error)
                }
               
            }
        }
    }
    
    func importFrom(_ jsonString: String) {
        let decoder = JSONDecoder()
         
        do {
            let demoApp = try decoder.decode(XCAppStruct.self, from: jsonString.data(using: .utf8)!)
            importFrom(demoApp)
        } catch {
            print(error)
        }
       // print(jsonString)
    }
    
    func export() {
        exportedString = XCAppStruct(projects: projects.map {$0.asStruct()}).asJson
    }
    
    func importFrom(_ app: XCAppStruct) {
        
        guard let modelContext = modelContext else { return }
        resetData(modelContext)
        
        do {
            try modelContext.save()
        } catch {
            print(error)
        }
        
       let projects =  app.projects.map {
            XCProject.fromStruct($0)
        }
        
        for pro in projects {
            modelContext.insert(pro)
            for work in pro.workflows {
                modelContext.insert(work)
                for run in work.runs {
                    modelContext.insert(run)
                }
            }
            
            if let acc = pro.account {
                modelContext.insert(acc)
                for repo in acc.repos {
                    modelContext.insert(repo)
                }
            }
        }
        
        do {
            try modelContext.save()
        } catch {
            print(error)
        }
        
        fetch(bypassThrottler: true)
    }
}
 
