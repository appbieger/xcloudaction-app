//
//  MainViewRunsHeader.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 21.09.23.
//

import SwiftUI

struct MainViewRunsHeader: View {
    let workflow: XCWorkflow
    var body: some View {
        VStack(alignment: .leading, spacing: 2.0) {
            HStack(alignment: .top) {
                Image(systemName: Image.XCImageName_Workflow)
                   
                    .font(.system(size: 20, weight: .thin))
                    .padding(.top,3)
                    
                VStack(alignment: .leading, spacing: 5.0) {
                    Text(workflow.name).font(.title).fontWeight(.bold)
                    HStack {
                        
                        XCDetailCell_StatusIcon(modelStatus: workflow.runStatus)
                        Divider()
                        Text("\(workflow.runs.count) Runs")
                            .font(.subheadline)
                            .multilineTextAlignment(.leading)
                    }.frame(height: 13)
                   
                }
                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 0.0) {
                MainViewRunsHeader(workflow: XCWorkflow.preview1)
            Divider()
        Text("Test").frame(height: 100)
    }
  
}
