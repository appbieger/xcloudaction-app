import SwiftUI
import StoreKit
import SwiftData 
import MacControlCenterUI

@main
struct Xcloud_ActionApp: App {
    @State var isMenuPresented: Bool = false
    let modelContainer = sharedModelContainer // sharedModelContainer    PreviewSampleData.container
    @State public var  mainViewCont = MainViewCont()
    @AppStorage("showMenuBarExtra") private var showMenuBarExtra = true
    
    init() {
        if ProcessInfo.processInfo.resetApp {
            mainViewCont.reset(modelContext: modelContainer.mainContext)
         }
     }
    
    var body: some Scene {
        WindowGroup("Xcloud Action", id: "xcloud-action") {
            MainView()
                .handlesExternalEvents(preferring: ["xcloudaction"], allowing: ["*"])
                .modelContainer(modelContainer)
                .environment( \.mainViewCont, mainViewCont)
                .onOpenURL {appOpenURL(url: $0)}
                .onAppear { initApp() }
                .subscriptionStatusTask(for: MainViewCont.storeGroupID) {Store.processTaskState($0,mainViewCont:mainViewCont)}
                .frame(idealWidth: 1200, idealHeight: 600)
        } .commands {
            CommandGroup(replacing: CommandGroupPlacement.importExport) {
                AppCommandImportButton(mainViewCont: $mainViewCont)
                AppCommandExportButton(mainViewCont: $mainViewCont)
                AppCommandAddAccountButton(mainViewCont: $mainViewCont)
                AppCommandAddProjectButton(mainViewCont: $mainViewCont) 
            }
        }
        
        Window("Xcloud Action Config", id: "xcloud-action-config") {
            XCSettingsView()
                .handlesExternalEvents(preferring: ["xcloudaction"], allowing: ["config"])
                .modelContainer(modelContainer)
                .environment( \.mainViewCont, mainViewCont)
        }
        Settings {
            XCSettingsView()
                .modelContainer(modelContainer)
                .environment( \.mainViewCont, mainViewCont)
        }
        
        MenuBarExtra("Xcloud Action", image: mainViewCont.menuIcon, isInserted: $showMenuBarExtra) {
             AppMenu(mainViewCont: $mainViewCont, isMenuPresented: $mainViewCont.showMenuBarExtraMenuPresented)
         }.menuBarExtraStyle(.window)
            .menuBarExtraAccess(isPresented: $mainViewCont.showMenuBarExtraMenuPresented) { _ in // <-- the magic ✨
                        // access status item or store it in a @State var
                   }
         .modelContainer(modelContainer)
         .environment( \.mainViewCont, mainViewCont)
        
    }
    
    @MainActor 
    func initApp() {
        mainViewCont.modelContext = modelContainer.mainContext
        Task {
            mainViewCont.fetch(bypassThrottler: true)
            mainViewCont.fetchAllServerProjects()
        }
    }
    
}
