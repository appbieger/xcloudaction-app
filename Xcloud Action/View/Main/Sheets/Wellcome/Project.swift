//
//  Project.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 12.09.23.
//

import SwiftUI

struct Project: View {
    @State private var shwowAddByURLSheet: Bool = false
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                
                Button("Add Project", systemImage: "plus", action: {shwowAddByURLSheet.toggle()})
                   .buttonStyle(.borderedProminent)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 14)
                    .padding(.top, 2)
                    .sheet(isPresented: $shwowAddByURLSheet, onDismiss: {  }, content: {
                        AddProjectByURL()
                    })
            }
       
            AddProject() .padding(.top, 30)
        }
      
    }
}

#Preview {
    WellcomeSheet(shwoWellcomeSheet: .constant(true), cont: WellcomeSheetCont(setp: .PROJECT ))
        .environment( \.mainViewCont, MainViewCont.preview)
}
