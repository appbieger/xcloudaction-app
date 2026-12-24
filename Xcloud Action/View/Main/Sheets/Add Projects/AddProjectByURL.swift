//
//  AddProjectByURL.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 08.09.23.
//

import SwiftUI
import SwiftData

struct AddProjectByURL: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State var project: AddProjectItems?
     
    private var selectedAccount:XCServerAccount? {
        appAccounts[optional: unit]
    }
    
    @State var url: String = ""
    @State var localizedError: Swift.Error?
    @State var lastFetchlocalizedError: Swift.Error?
    
    @Query(sort: \XCServerAccount.name)
    private var appAccounts: [XCServerAccount]
    
    var urlAsURL: URL? {
        URL(string: url)
    }
    
    var urlAsURLValidGithHubURL: URL? {
        urlAsURL?.absoluteString.contains("github.com/") ?? false ?   urlAsURL : nil
    }
    
    @State var unit: Int = 0
    
    var body: some View {
        NavigationStack {
            Form {
                Label {
                    Text("Add GitHub Project ")
                } icon: {
                    Image("IconOctocat")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 66)
                }
                
                Section {
                    Picker("Account", selection: $unit) {
                                ForEach(appAccounts.indices, id: \.self) { index in
                                    Text(self.appAccounts[index].wrappedName).tag(index)
                                }
                            }
                     
                    LabeledContent("") {
                        HStack {
                            if project != nil {
                                project.map { val in
                                        Label {
                                            HStack {
                                                Text(val.name )
                                            }
                                            
                                        } icon: {
                                            XCCachedAsyncImage(imageUrl: val.image, systemName: Image.XCImageName_Project , asCircle: false)
                                                .frame(width: 20, height: 20)
                                        }
                                }
                            } else {
                               Text( "Can not find Project")
                            }
                        }
                    }
                
                    HStack {
                        TextField("Project URL", text: $url )
                        
                        if lastFetchlocalizedError != nil {
                            Button {
                                 localizedError = lastFetchlocalizedError
                            } label: {
                                HStack(spacing: 2.0) {
                                    Image(systemName:  XCRunStatusType.ERROR.systemImageFill).foregroundColor(XCRunStatusType.ERROR.imageColor)
                                        .imageScale(.medium)
                                     
                                }
                                
                            }.buttonStyle(.borderless)
                        }
                       
                    }
                    
                    Button("Demo") {
                        url = URL.flutter().absoluteString
                    }
                } 
            }
        }
        .errorAlert(error: $localizedError)

        .onChange(of: urlAsURLValidGithHubURL, { _, newValue in
            print("new URL \(newValue?.absoluteString ?? "")")
            
            Task {
                do {
                    if let selectedAccount  = selectedAccount {
                        let token = selectedAccount.accessToken
                        let projectId = urlAsURLValidGithHubURL?.gitHubProjectName()
                        let accountPath = selectedAccount.path
                        let accountName = selectedAccount.wrappedName
                        if let projectInfo = try await XCConnectorGithub.fetchProjectInfo(token: token ?? "", projectId:  projectId ?? "") {
                            let projectPath = accountPath.appending(projectId ?? "")
                            withAnimation {
                                project = AddProjectItems(name: projectInfo.name ?? "",
                                                          path: projectPath,
                                                          link: projectInfo.htmlUrl,
                                                          image: projectInfo.avatarURL,
                                                          isPartOfApp: -1,
                                                          workflows: -1,
                                                          accountName: accountName   ,
                                                          accountPath: accountPath,
                                                          serverId: projectInfo.projectId ?? "")
                            }
                           
                        }
                        withAnimation {
                            lastFetchlocalizedError = nil
                        }
                    }
                } catch {
                    withAnimation {
                    lastFetchlocalizedError = error
                    }
                }
                
            }
            
        })
        .scenePadding()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") {
                    addProject(project!)
                }.disabled(project == nil)
            }
        }
        .frame(width: 400, height: 200)
    }
    
    func continueAction() {
        //  experience = selection
        dismiss()
    }
    
    func addProject(_ project: AddProjectItems) {
        print("Add \(project.path)")
        Task.detached {
            do {
                let fetcher =  GitHubFetcher(container: modelContext.container)
                _ = try await  fetcher.addProject(project)
            } catch {
                print(error)
            }
            dismiss()
        }
    }
}

#Preview {
    AddProjectByURL(project: AddProjectItems.preview)
}
