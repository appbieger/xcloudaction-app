//
//  NeedAccountView.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 25.09.23.
//

import SwiftUI

struct NeedAccountView: View {
    @Environment(\.mainViewCont) private var mainViewCont
    var body: some View {
        ContentUnavailableView {
            Label("No Account", systemImage: Image.XCImageName_NoAccount)
        } description: {
            Text("Sign in with GitHub, or try the app with sample projects.")
        } actions: {
            // 2
            Button("Add Account") {
                mainViewCont.shwoAccountSheet.toggle()
            }
            .buttonStyle(.borderedProminent)
            Button("Try Demo") {
                Task { await mainViewCont.startDemo() }
            }
        }
    }
}

#Preview {
    NeedAccountView()
}
