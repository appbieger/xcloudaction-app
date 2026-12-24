//
//  XCToolBarStatus.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 20.09.23.
//

import SwiftUI

struct XCToolBarStatus: ToolbarContent {
    @Environment(\.mainViewCont) private var mainViewCont
    @State var localizedError: Swift.Error?
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .status) {
            HStack {
                HStack {
                        HStack(spacing: 4) {
                            Image(systemName: mainViewCont.appConnectionState.systemImage)
                                .imageScale(mainViewCont.appConnectionState.imageScale).padding(0)
                                .foregroundColor(mainViewCont.appConnectionState.systemImageColor)
                            Text(  mainViewCont.appConnectionState.text  )
                        }.onTapGesture {
                            localizedError =  mainViewCont.appConnectionState.error 
                        }
                    
                    Spacer()
                  //  Text("Running | 5 Workflows")
                }.padding(3)
                    .padding(.horizontal, 3).font(.callout)
                    .font(.callout).padding(.horizontal, 3)
            }.background(Color.secondary.opacity(0.2))
                .cornerRadius(4)
                .frame(width: 400)
                .errorAlert(error: $localizedError)
            
        }
        
    }
}
 
#Preview {
    NavigationSplitView {
        Text("Test").frame(width: 300)
            .toolbar {XCToolBarStatus()}
    } detail: {
        Text("Test")
          
    }   .environment( \.mainViewCont, MainViewCont.preview)
}
 
