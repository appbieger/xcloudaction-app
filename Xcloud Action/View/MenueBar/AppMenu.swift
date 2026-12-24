//
//  AppMenu.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 26.09.23.
//

import SwiftUI
import MacControlCenterUI

struct AppMenu: View {
    @Environment(\.openURL) private var openURL
    @Binding var mainViewCont: MainViewCont
    @Binding var isMenuPresented: Bool
    @Environment(\.modelContext) private var modelContext
    @State var localizedError: Swift.Error?
    
    @State private var expanded: Set<String> = []
    
    var body: some View {
        @Bindable var mainViewCont = mainViewCont
        VStack(alignment: .leading) {
            ForEach(Experience.menuebarItems) { item in
                HStack {
                    Image(systemName:  item.imageName).foregroundColor(.blue)
                        .frame(width: 15, height: 15)
                    Text(item.localizedName)
                }
                .onTapGesture {
                    mainViewCont.sideBarPathSelection = item.rawValue
                    isMenuPresented.toggle()
                    openURL(URL(string : "xcloudaction://open")!)
                }
                .frame(height: 15)
                .tint(.blue)
            }
             
            if !mainViewCont.projects.isEmpty {
                Divider()
                Text("Projects").foregroundColor(.secondary)
                ForEach(mainViewCont.projects) { project in
                    
                    ProjectCellView(isLocked: project.isLocked,
                                    name: project.name,
                                    localizedError: $localizedError,
                                    projectlocalizedError:  project.localizedError,
                                    showFetchingIndicator: project.showFetchingIndicator,
                                    image: project.image,
                                    hasError: project.hasError,
                                    status: project.projectStatus)
                    .onTapGesture {
                        if project.isLocked {
                            mainViewCont.lockedContentIsSelected()
                        } else {
                            mainViewCont.sideBarPathSelection = project.id
                        }
                        isMenuPresented.toggle()
                        openURL(URL(string : "xcloudaction://open")!)
                    }
                    .frame(height: 15) 
                }
            }
            
            Divider()
            SettingsLink(label: {
                HStack {
                    Text("Perferences...")
                    Spacer()
                }    .contentShape(Rectangle())
          
            }).buttonStyle(.plain)
                 
            Divider()
           
            // swiftlint:disable:next superfluous_disable_command
            HStack {
                Text("Quit")
                Spacer()
            }    .contentShape(Rectangle())
            .onTapGesture {
                NSApplication.shared.terminate(nil)
            }
                 
        }
        .scrollDisabled(true)
        .errorAlert(error: $localizedError)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

extension XCProject {
    var  openInAppURL : URL {
        URL(string: "xcloudaction://project/\(path)")!
    }
}
