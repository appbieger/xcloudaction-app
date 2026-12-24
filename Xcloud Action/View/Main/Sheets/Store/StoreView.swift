//
//  StoreView.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 25.09.23.
//

import SwiftUI

struct StoreView: View {
    @Environment(\.mainViewCont) private var mainViewCont
    
    var body: some View {
        HStack {
            Spacer()
            VStack {Spacer()
                VStack {
                    
                }
                Text("You are using the free version of Xcloud Action. Switch to Xcloud Action Pro to see all features.").multilineTextAlignment(.center).frame(maxWidth: 300)
                        Button("Unlock All Features", systemImage: Image.XCImageName_Store) {
                            mainViewCont.shwoStoreSheet.toggle()
                        }.buttonStyle(.borderedProminent)
                Spacer()
            }
            Spacer()
        }.background(.ultraThinMaterial)
    }
}

#Preview {
    StoreView()
}
