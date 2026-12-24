//
//  Info.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 12.09.23.
//

import SwiftUI

struct Start: View {
    var body: some View {
        VStack {
            Image("XCloudAction")
            Text("Welcome to Xcloud Action")
                .font(.largeTitle)
            Text("A native macOS CI/CD client for GitHub Actions")
                .font(.subheadline)
        }
       
            .frame(width: 600, height: 350)
    }
}

#Preview {
    WellcomeSheet(shwoWellcomeSheet: .constant(true), cont: WellcomeSheetCont(setp: .START ))
        .environment( \.mainViewCont, MainViewCont.preview)
}
