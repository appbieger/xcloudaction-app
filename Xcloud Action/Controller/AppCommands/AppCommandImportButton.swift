//
//  AppCommandImportButton.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 28.09.23.
//

import SwiftUI

struct AppCommandImportButton: View {
    @Binding var mainViewCont: MainViewCont
    var body: some View {
        Button("Import ...") {  mainViewCont.shwoFileImporter.toggle()
        }
    }
}
 
struct AppCommandExportButton: View {
    @Binding var mainViewCont: MainViewCont
    var body: some View {
        Button("Export ...") {
            mainViewCont.export()
            mainViewCont.shwoFileExporter.toggle()
        }
    }
}

struct AppCommandAddAccountButton: View {
    @Binding var mainViewCont: MainViewCont
    var body: some View {
        Button("Add Account") {
            mainViewCont.shwoAccountSheet.toggle()
        }
    }
}

struct AppCommandAddProjectButton: View {
    @Binding var mainViewCont: MainViewCont
    var body: some View {
        Button("Add Project") {
            mainViewCont.shwoProjectSheet.toggle()
        }
    }
}
