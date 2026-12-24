import SwiftUI

struct XCPurchaseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    
    @State    var shwoStoreSheet = false
    
    var body: some View {
        
        VStack {
            Image("XCloudAction")
            Text(mainViewCont.isPro ? "Xcloud Action Pro" : "Xcloud Action Free")
            
            Button(mainViewCont.isPro ? "Change Plan" : "Upgrade", action: {shwoStoreSheet.toggle()})
            .buttonStyle(.borderedProminent)
                .sheet(isPresented: $shwoStoreSheet) { StoreSheet() }
                .padding(.top)
        }

    }
}

#Preview {
    XCPurchaseView()
        .environment( \.mainViewCont, MainViewCont.preview)
}
