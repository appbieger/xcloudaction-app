//
//  AddAccountCell.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 19.09.23.
//

import SwiftUI

struct AddAccountCell: View {
    let name: String
    let status: String
    let image: URL?
    let hasError: Bool
    let isFetching: Bool
    let localizedError: LocalizedError?
    let accountPath: String
    
    @State var showLocalizedError: Swift.Error?
    
    @State var showingAccountDetailSheet = false
    
    var body: some View {
        Label {
                 HStack(alignment: .top) {
                     VStack(alignment: .leading) {
                         Text(name )
                         Text( status )
                             .font(.subheadline)
                             .foregroundColor(.secondary)
                     }
                    Spacer()
                    Button(" ", systemImage: Image.XCImageName_ERROR, action: {
                        showLocalizedError =  localizedError
                    })
                    .buttonStyle(.borderless)
                    .opacity(hasError ? 1.0 : 0.0)
                    
                    ProgressView()
                        .controlSize(.small)
                        .opacity(isFetching ? 1.0 : 0.0)
                    
                    Button("", systemImage: "info.circle") {
                        showingAccountDetailSheet.toggle()
                    }.buttonStyle(.borderless)
                         .foregroundColor(.secondary)
                         .font(.title3)
                         
                }
            
        } icon: {
            XCCachedAsyncImage(imageUrl: image, systemName: Image.XCImageName_Account , asCircle: true).frame(width: 33, height: 33) 
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 7)
        .errorAlert(error: $showLocalizedError)
        .sheet(isPresented: $showingAccountDetailSheet, onDismiss: {}, content: { AddAccountDatail(accountPath: accountPath)})
        
    }
}
 
#Preview {
    Form {
        List {
            AddAccountCell(name:            XCServerAccount.preview1.wrappedName,
                           status:          XCServerAccount.preview1.status,
                           image:           XCServerAccount.preview1.image,
                           hasError:        XCServerAccount.preview1.hasError,
                           isFetching:      XCServerAccount.preview1.isFetching,
                           localizedError:  XCServerAccount.preview1.localizedError,
                           accountPath:     XCServerAccount.preview1.path)
            
            AddAccountCell(name:            XCServerAccount.preview2.wrappedName,
                           status:          XCServerAccount.preview2.status,
                           image:           XCServerAccount.preview2.image,
                           hasError:        XCServerAccount.preview2.hasError,
                           isFetching:      XCServerAccount.preview2.isFetching,
                           localizedError:  XCServerAccount.preview2.localizedError,
                           accountPath:     XCServerAccount.preview2.path)
            
            AddAccountCell(name:            XCServerAccount.preview3.wrappedName,
                           status:          XCServerAccount.preview3.status,
                           image:           XCServerAccount.preview3.image,
                           hasError:        XCServerAccount.preview3.hasError,
                           isFetching:      XCServerAccount.preview3.isFetching,
                           localizedError:  XCServerAccount.preview3.localizedError,
                           accountPath:     XCServerAccount.preview3.path)
            
            AddAccountCell(name:            XCServerAccount.preview4.wrappedName,
                           status:          XCServerAccount.preview4.status,
                           image:           XCServerAccount.preview4.image,
                           hasError:        XCServerAccount.preview4.hasError,
                           isFetching:      XCServerAccount.preview4.isFetching,
                           localizedError:  XCServerAccount.preview4.localizedError,
                           accountPath:     XCServerAccount.preview4.path)
        }
    }.padding()
        .formStyle(.grouped)

}
 
