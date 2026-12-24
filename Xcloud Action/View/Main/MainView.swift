import SwiftUI
import Combine
import SwiftData

struct MainView: View {
    
    @Environment(\.mainViewCont) private var mainViewCont
    var didRemoteChange = NotificationCenter.default.publisher(for: .NSPersistentStoreRemoteChange).receive(on: RunLoop.main)
    @Environment(\.modelContext) private var modelContext
    @State var currentDate = Date.now
    let timer = Timer.publish(every: 60, tolerance: 5.5, on: .main, in: .common).autoconnect()
    
    var body: some View {
        @Bindable var mainViewCont = mainViewCont
         
        ZStack {
            ExportDummy()
             ImportDummy()
            if      mainViewCont.showLoadingIndicator { Text("") } else if mainViewCont.needConfig { NeedConfigView() } else {
                NavigationSplitView {
                    MainSidebarView()
                } content: {
                    MainViewWorkflows()
                } detail: {
                    MainViewRuns()
                } 
            } 
        }
        .sheet(isPresented: $mainViewCont.shwoProjectSheet,  onDismiss: fecht) { AddProjectSheet() }
        .sheet(isPresented: $mainViewCont.shwoAccountSheet,  onDismiss: fecht) { AddAccountSheet() }
        .sheet(isPresented: $mainViewCont.shwoStoreSheet,    onDismiss: fecht) { StoreSheet() }
        .sheet(isPresented: $mainViewCont.shwoWellcomeSheet, onDismiss: fecht) { WellcomeSheet(shwoWellcomeSheet: $mainViewCont.shwoWellcomeSheet)  }
        .onReceive(timer) { _ in  mainViewCont.fetchAllServerProjects()  }
        .onReceive(self.didRemoteChange) { _ in   fecht()  }
        .toolbar {
            if mainViewCont.showStoreButton {
                XCToolBarStore()
            }
        }
    }
    
    func fecht() {
        mainViewCont.fetch()
    }
}

#Preview {
    MainView()
        .frame(width: 500, height: 500)
        .environment( \.mainViewCont, MainViewCont.preview)
}

extension Color {
    /// Return a random color
    static var random: Color {
        return Color(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1)
        )
    }
}

struct XCSidebarAddProjectCellView: View {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some View {
        VStack(spacing: 0) {
            
            HStack {
                Button("Add Project", systemImage: "plus", action: {mainViewCont.shwoProjectSheet.toggle()})
                    .buttonStyle(.borderless)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 14)
                    .padding(.top, 2)
                Spacer()
            }
        }
    }
}

struct XCSidebarConfigCellView: View {
    var body: some View {
        VStack(spacing: 0) {
            
            HStack {
                SettingsLink {
                    Label("Settings", systemImage: "plus")
                }.keyboardShortcut(",", modifiers: .command)
                    .buttonStyle(.borderless)
                
                    .padding(.horizontal, 14)
                    .padding(.bottom, 14)
                    .padding(.top, 2)
                Spacer()
            }
        }
    }
}

extension EnvironmentValues {
    var mainViewCont: MainViewCont {
        get {self[MainViewContKey.self] }
        set { self[MainViewContKey.self]  = newValue}
    }
}

private struct MainViewContKey: EnvironmentKey {
    static var defaultValue: MainViewCont =  MainViewCont()
}
