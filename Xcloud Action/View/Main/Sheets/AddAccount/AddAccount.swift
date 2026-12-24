//
//  AddAccount.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 08.09.23.
//

import SwiftUI
import SwiftData

struct AddAccountSheet: View {
    var body: some View {
        AddAccount()
    }
}

struct AddAccount: View {
    // @Binding var experience: Experience?
    @Environment(\.dismiss) private var dismiss
    // @State private var selection: Experience?
    
    let minIconSize = 100.0
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    
    @Query(sort: \XCServerAccount.name)
    private var accounts: [XCServerAccount]
    
    @State var showingAlert = false
    @State var selectedAccountPath: String?
    @State var showingAccountDetailSheet = false
    @State var localizedError: Swift.Error?
    
    @State var showOkButton = true
    
    var body: some View {
        NavigationStack {
            VStack {
                /*
                HStack{
                    Text("Accounts")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                       // .lineLimit(2, reservesSpace: true)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                        //.padding()
                    Spacer()
                }
                */
                if accounts.isEmpty {
                    ContentUnavailableView(label: {
                        Label("No Account", systemImage: Image.XCImageName_Account)
                    }, description: {
                        Text("XCloudAction need a authorisres Account to fetch Projects")
                    }, actions: {
                        Button( "Add Account" , systemImage: "plus", action: {  addAccount()})
                        Button("Try Demo") { Task { await mainViewCont.startDemo() } }
                            .help("Explore the app with sample projects. No GitHub account needed.")
                    })
                    
                } else {
                    Form {
                        Section {
                            ForEach(accounts, id: \.self) { account in
                                AddAccountCell(name: account.wrappedName,
                                               status: account.status,
                                               image: account.image,
                                               hasError: account.hasError,
                                               isFetching: account.isFetching,
                                               localizedError: account.localizedError,
                                               accountPath: account.path)
                             
                                /*
                                .onTapGesture(perform: {
                                    selectedAccountPath = account.path
                                    showingAccountDetailSheet.toggle()   })
                                 */
                            }
                        } footer: {
                            VStack(alignment: .trailing) {
                                Button( "Add Account ..."  , action: {  addAccount()})
                            }
                        }
                      
                    }
                    .formStyle(.grouped)
                   
                }
                Spacer()
            }
            .scenePadding()
            
        }
        .errorAlert(error: $localizedError)
        .toolbar {
            if showOkButton {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Ok").frame(minWidth: XCMinButtonWith)
                    }
                }
            }
         
        }
        .frame(width: 600, height: 350)
         
        .alert("To access GitHub XCloudAction need an Accesstoken. Continue with Github to recive a Access Token", isPresented: $showingAlert) {
            
            Button("Continue") {
                Task {
                    let retTocken = try await XCConnectorGithub.getOAuthToken()
                    let fetcher = GitHubFetcher(container: modelContext.container)
                    if let selectedAccountPath = selectedAccountPath { 
                        try await fetcher.addToken( selectedAccountPath  , token:retTocken )
                        try await fetcher.updateAccountInfos( selectedAccountPath  )
                        try await fetcher.updateAccountRepoInfos(selectedAccountPath)
                    }
                  
                }
            }
            Button("Cancel") {
                showingAlert.toggle()
            }
        }
     //   .sheet(isPresented: $showingAccountDetailSheet, onDismiss: {}, content: { AddAccountDatail(accountPath: $selectedAccountPath)})
    }
    
    func continueAction() {
        dismiss()
    }
    
    @MainActor
    func  addAccount() {
        let accountPath = UUID().uuidString
        let acc = XCServerAccount(timestamp: Date.now, name: "", path: accountPath)
        modelContext.insert(acc)
        selectedAccountPath = accountPath
        showingAlert.toggle()
        
    }
}

#Preview {
              AddAccount()
                  .modelContainer(PreviewAccountSampleData.container)
}

let  XCMinButtonWith: CGFloat  =  75.0

actor PreviewAccountSampleData {
    
    @MainActor
    static var container: ModelContainer = {
        // swiftlint:disable:next force_try
        return try! inMemoryContainer()
    }()
    
    static var inMemoryContainer: () throws -> ModelContainer = {
        let schema = Schema([
            XCProject.self, XCWorkflow.self, XCRun.self, XCServerAccount.self, XCServerAccountRepo.self
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        // swiftlint:disable:next force_try
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        
        Task { @MainActor in
            var acc1 = XCServerAccount(timestamp: Date.now, name: "appbieger", path: "demo1XCServerAccount_Path", serverId: "demo1XCServerAccount", token:  "gho_previewTokenNotReal", image: URL.appbiegerImage())
            
            var acc2 = XCServerAccount(timestamp: Date.now  )

            container.mainContext.insert(acc1)
            container.mainContext.insert(acc2)
            
        }
        return container
    }
}

extension View {
    func errorAlert(error: Binding<Error?>, buttonTitle: String = "OK") -> some View {
        let localizedAlertError = LocalizedAlertError(error: error.wrappedValue)
        return alert(isPresented: .constant(localizedAlertError != nil), error: localizedAlertError) { _ in
            Button(buttonTitle) {
                error.wrappedValue = nil
            }
        } message: { error in
            Text(error.recoverySuggestion ?? "")
        }
    }
}

struct LocalizedAlertError: LocalizedError {
    let underlyingError: LocalizedError
    var errorDescription: String? {
        underlyingError.errorDescription
    }
    var recoverySuggestion: String? {
        underlyingError.recoverySuggestion
    }
    
    init?(error: Error?) {
        guard let localizedError = error as? LocalizedError else { return nil }
        underlyingError = localizedError
    }
}
