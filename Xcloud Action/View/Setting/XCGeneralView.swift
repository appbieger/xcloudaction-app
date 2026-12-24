import SwiftUI
import ServiceManagement

struct XCGeneralView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    
    @AppStorage("showMenuBarExtra") private var showMenuBarExtra = true
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    
    var body: some View {
        VStack {
            Spacer()
            Form {
                Section {
                    Toggle("Launch at login", isOn: $launchAtLogin)
                        .onChange(of: launchAtLogin) { _, enabled in
                            do {
                                if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                            } catch {
                                launchAtLogin = SMAppService.mainApp.status == .enabled
                            }
                        }
                    Toggle("Show MenuBar", isOn: $showMenuBarExtra)
                    Button {
                        mainViewCont.reset(modelContext: modelContext)
                    } label: {
                        Text("Reset App")
                    }.padding()
                }
            }
            Spacer()
        }
    }
}

#Preview {
    XCGeneralView()
 
}
 
