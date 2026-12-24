//
//  NeedConfigView.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 25.09.23.
//

import SwiftUI

struct NeedConfigView: View {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some View {
        ZStack {
            if mainViewCont.needAccount {
                NeedAccountView()
            } else {
                ContentUnavailableView {
                    Label("No Project", systemImage: Image.XCImageName_NoProject)
                } description: {
                    Text("")
                } actions: {
                    // 2
                    Button("Add Project") {
                        mainViewCont.shwoProjectSheet.toggle()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
     
        .toolbar {
            XCToolBarAccount()
        }
    }
}

#Preview {
    NeedConfigView()
}
