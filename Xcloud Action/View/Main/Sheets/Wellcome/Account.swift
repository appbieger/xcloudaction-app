//
//  Account.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 12.09.23.
//

import SwiftUI

struct Account: View {
    var cont: WellcomeSheetCont
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    @State var showingAlert = false
    var body: some View {
        AddAccount()
        .padding(.top, 80)
        .frame(width: 600, height: 350)
    }
 
}

#Preview {
    WellcomeSheet(shwoWellcomeSheet: .constant(true), cont: WellcomeSheetCont(setp: .ACCOUNT , accounts: [XCServerAccount.preview1, XCServerAccount.preview2]))
        .environment( \.mainViewCont, MainViewCont.preview)
}
