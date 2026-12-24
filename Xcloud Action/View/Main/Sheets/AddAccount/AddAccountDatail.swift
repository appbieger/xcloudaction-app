//
//  AddAccountDatail.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 08.09.23.
//

import SwiftUI
import SwiftData

struct AddAccountDatail: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \XCServerAccount.name)
    private var accounts: [XCServerAccount]
   let accountPath: String?
     
    var account: XCServerAccount? {
        accounts.first {$0.path == accountPath}
    }
    
    @State private var overText = false
    @State private var overLinkText = false
    
    var tokenIsPresent: Bool {
        account?.token != nil
    }
    
    var body: some View {
        NavigationStack {
            HStack {
                XCCachedAsyncImage(imageUrl: account?.image, systemName: Image.XCImageName_Account, asCircle: true)
                    .frame(width: 60, height: 60)
                    .padding(.top)
            }
            Form {
                LabeledContent("Name", value: account?.name ?? "" )
                LabeledContent("Account ID") {
                    Link(destination: account?.link ?? .gitHubURL()) {
                        Label(account?.serverId ?? "", systemImage: overLinkText ? "link" : "")
                    } .onHover { overLinkText = $0 }
                }
                ZStack {
                    LabeledContent("Token", value: account?.accessToken?.trunc(length: 20, trailing: "...") ?? "" ).opacity((tokenIsPresent && !overText )  ? 1.0 : 0.0)
                    HStack {
                        Text("Token")
                        Spacer()
                        Button("Request Token") {
                            Task {
                                let retTocken = try await XCConnectorGithub.getOAuthToken()
                                let fetcher = GitHubFetcher(container: modelContext.container)
                                try await fetcher.addToken( accountPath ?? "", token:retTocken )
                                try await fetcher.updateAccountInfos( accountPath ?? "")
                            }
                        }
                    }.opacity(  (   overText || !tokenIsPresent )  ?    1.0 :  0.0)
                
                }
                .onHover { overText = $0 }
                   
                VStack(alignment: .center) {
                    Button("Delete Account") {
                        Task {
                            let fetcher = GitHubFetcher(container: modelContext.container)
                            try await fetcher.deleteAccount( account?.path ?? "")
                            dismiss()
                        }
                    }
                }
                
            }.formStyle(.grouped)
                .scenePadding()
            
        }
        
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Ok") {   dismiss() }.frame(minWidth: XCMinButtonWith)
            }
             
        }
        .frame(width: 600, height: 350)
    }
    
    var columns: [GridItem] {
        [ GridItem(.adaptive(minimum: 150)) ]
    }
    
    func continueAction() {
        dismiss()
    }
}

#Preview {
    AddAccountDatail( accountPath: XCServerAccount.preview1.path)
        .modelContainer(PreviewSampleData.container)
}
