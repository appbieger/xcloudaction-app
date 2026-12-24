//
//  WellcomeSheet.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 11.09.23.
//

import SwiftUI

enum WellcomeSheetStep {
    case START
    case ACCOUNT
    case PROJECT
    case DONE
    
    var title: String {
        switch self {
        case .START: " "
        case .ACCOUNT: "Account"
        case .PROJECT: "Project"
        case .DONE: "Completed"
        }
    }
    
    var next: WellcomeSheetStep {
        switch self {
        case .START: .ACCOUNT
        case .ACCOUNT: .PROJECT
        case .PROJECT: .DONE
        case .DONE: .DONE
        }
    }
    
    var prev: WellcomeSheetStep {
        switch self {
        case .START: .START
        case .ACCOUNT: .START
        case .PROJECT: .ACCOUNT
        case .DONE: .PROJECT
        }
    }
}

@Observable
class WellcomeSheetCont {
    
    var accounts: [XCServerAccount] = []
    var projects: [XCProject] = []
    
    init(setp: WellcomeSheetStep , accounts: [XCServerAccount] = []) {
        self.setp = setp
        self.accounts = accounts
    }
    
    var setp: WellcomeSheetStep = .START
    
    func next() {
        setp = setp.next
    }
    func prev() {
        setp = setp.prev
    }
    
    var nextButtonVisible: Bool {
        setp != .DONE
    }
    var nextButtonEnabled: Bool {
        switch setp {
        case .START: false
        case .ACCOUNT: hasAccounts
        case .PROJECT: false
        case .DONE: false
        }
    }
    var cancelButtonVisible: Bool {
        setp != .DONE
    }
    var prevButtonVisible: Bool {
        setp != .START
    }
    
    var doneButtonVisible: Bool {
        setp == .DONE
    }
    
    func fetch( _ mainViewCont: MainViewCont) {
        projects = mainViewCont.fetchProjects()
        accounts = mainViewCont.fetchServerAccount()
    }
    
    var hasAccounts: Bool {
        !accounts.isEmpty
    }
    
    var hasProjects: Bool {
        !projects.isEmpty
    }
}

struct WellcomeSheet: View {
    @Binding var shwoWellcomeSheet: Bool
    @Environment(\.dismiss) private var dismiss
    var didRemoteChange = NotificationCenter.default.publisher(for: .NSPersistentStoreRemoteChange).receive(on: RunLoop.main)
 
    @Environment(\.mainViewCont) private var mainViewCont
    @State var cont: WellcomeSheetCont = WellcomeSheetCont(setp: .START)

    var body: some View {
        NavigationStack {
            VStack {
                ZStack {
                    switch cont.setp {
                    case .START: Start()
                    case .ACCOUNT: Account(cont: cont)
                    case .PROJECT: Project()
                    case .DONE: Done()
                    }
                    VStack {
                        HStack {
                            Text(cont.setp.title)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .lineLimit(2, reservesSpace: true)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.8)
                                .padding()
                            Spacer()
                        }
                        Spacer()
                    }
                }
                Spacer()
            }
            .scenePadding()
 
        }
 
        .toolbar {
            if cont.cancelButtonVisible {
                ToolbarItem(placement: .destructiveAction) {
                    Button("Cancel") {  dismiss() }
                }
            }
            if cont.prevButtonVisible {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") {   cont.prev() }
                }
            }
            if cont.nextButtonVisible {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Next") {   cont.next() }
                }
            }
         
            if cont.doneButtonVisible {
                ToolbarItem(placement: .primaryAction) {
                    Button("Completed") {  
                        mainViewCont.fetchAllServerProjects()
                        mainViewCont.sideBarPathAsExperience = .run
                        dismiss()
                    }
                }
            }
        }
       
        .onReceive(self.didRemoteChange) { _ in
            cont.fetch(mainViewCont)
        }
        .onAppear {
            cont.fetch(mainViewCont)
        }
    }
}

#Preview {
    WellcomeSheet(shwoWellcomeSheet: .constant(true), cont: WellcomeSheetCont(setp: .ACCOUNT ))
        .environment( \.mainViewCont, MainViewCont.preview)
}
