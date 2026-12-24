//
//  XCAboutView.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 28.09.23.
//

import SwiftUI

struct XCAboutView: View {
    @Environment(\.openURL) private var openURL
    var body: some View {
        VStack(alignment: .leading, spacing: 9.0) {
            Text("More comming soon")
            
                .font(.system(size: 20))
                .fontWeight(.bold)
               
            Text("This is a V1, lots more content is coming. We're curious what you'd like added first, so let us know if you want. Our contacts are just below Contact")
                
                .foregroundColor(.secondary)
            Text("Contact us and send feedback")
                .padding(.top)
                .font(.system(size: 20))
                .fontWeight(.bold)
            
            Text("We would love to receive feedbacks. Tell us what you like, what could be improved, what is currently missing or anything you want.")
                .foregroundColor(.secondary)
            
            HStack {
                Spacer()
                Button {
                    openURL(URL(string: "mailto:stephan@appbieger.com")!)
                } label: {
                    Image("Mail")
                }
                .padding(.top)
                .buttonStyle(.borderless)
                Spacer()
            }

            Text("About us")
                .font(.system(size: 20))
                .fontWeight(.bold)
                .padding(.top)
            Text("This app is made by small indie developer team. Its purpose is to help you with controlling youre CI/CD Server. We hope this will allow you to create your apps more quickly and easily.")
                .foregroundColor(.secondary)
            HStack(spacing: 16.0) {
                Spacer()
                Link("Terms of Use", destination: Constants.termsOfServiceURL)
                        Link("Privacy Policy", destination: Constants.privacyPolicyURL)
                Spacer()
                
            }.padding(.top).padding(.top).padding(.bottom)
            Spacer()
        }
        .padding()
        .padding(.top)
        .frame(width:400, height: 500)
    }
}

#Preview {
    XCAboutView()
}
