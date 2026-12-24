//
//  ProjectCellView.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 26.09.23.
//

import SwiftUI

struct ProjectCellView: View {
    let isLocked: Bool
    let name: String
    @Binding var localizedError: Swift.Error?
    let projectlocalizedError: LocalizedError?
    let showFetchingIndicator: Bool
    let image: URL?
    let hasError: Bool
    let status: XCRunStatusType?
    var body: some View {
        HStack {
            Label {
                HStack(spacing: 5) {
                    Text("\(name)").foregroundColor(isLocked ? Color.secondary : Color.primary) 
                    Spacer()
                    if showFetchingIndicator {
                        ProgressView()
                            .controlSize(.small)
                    }
                    
                    if hasError {
                        Button(" ", systemImage: Image.XCImageName_ERROR, action: {
                            localizedError = projectlocalizedError
                        })
                         .buttonStyle(.borderless)
                    }
                    
                    if isLocked {
                        Image(systemName: Image.XCImageName_Store)
                    } 
                }
            } icon: {
                XCCachedAsyncImage(imageUrl: image, systemName: Image.XCImageName_Project , asCircle: false).opacity(isLocked ? 0.5 : 1.0)
            }
        }
        .contentShape(Rectangle())
    }
}

struct ProjectCellView1: View {
    let isLocked: Bool
    let name: String
    @Binding var localizedError: Swift.Error?
    let projectlocalizedError: LocalizedError?
    let showFetchingIndicator: Bool
    let image: URL?
    let hasError: Bool
    var body: some View {
     
            Label {
                    Text("\(name)") 
                
            } icon: {
                XCCachedAsyncImage(imageUrl: image, systemName: Image.XCImageName_Project , asCircle: false).opacity(isLocked ? 0.5 : 1.0)
            }
      
    }
}
/*
#Preview {
    ProjectCellView()
}
*/
