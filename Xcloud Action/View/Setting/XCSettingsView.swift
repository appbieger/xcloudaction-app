import SwiftUI

struct XCSettingsView: View {  
    var body: some View {
        TabView {
            XCGeneralView() 
                .tabItem {
                    Label("General", systemImage: Image.XCImageName_General)
                }
            
            AddAccount(showOkButton:false)
                .frame(height: 300)
                .tabItem {
                    Label("Account", systemImage: Image.XCImageName_Account)
                }
            
            AddProject()
                .frame(height: 300)
                .tabItem {
                    Label("Projects", systemImage: Image.XCImageName_Project)
                }
            
            XCPurchaseView()
                .frame(height: 300)
                .tabItem {
                    Label("Purchase", systemImage: "bag")
                }
            
            XCAboutView()
                 
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }.frame(width: 830)
    }
}

#Preview {
    XCSettingsView() 
}
