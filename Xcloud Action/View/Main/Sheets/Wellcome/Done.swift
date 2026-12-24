//
//  Done.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 12.09.23.
//

import SwiftUI

struct Done: View {
    var body: some View {
        HStack {
            HStack {
                Image(systemName: "checkmark.circle.fill") .font(.system(size: 40))
                    .scaledToFill()
                    .foregroundColor(.green)
                  
                Text("Completed").font(.title)
            }
                
        }
        .frame(width: 600, height: 350)
    }
}

#Preview {
    WellcomeSheet(shwoWellcomeSheet: .constant(true), cont: WellcomeSheetCont(setp: .DONE ))
        .environment( \.mainViewCont, MainViewCont.preview)
}
