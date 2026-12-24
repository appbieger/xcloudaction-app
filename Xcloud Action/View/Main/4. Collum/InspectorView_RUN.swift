import SwiftUI

struct XCLabeledContent: View {
    let name: String
    let value: String
    let link: URL? = nil
    
    var body: some View {
        HStack(alignment: .top) {
            HStack {
                Spacer()
                Text(name)
            }  .frame(width: 80)
            HStack {
                Text(value)
                Spacer()
            }
          
        }.font(.subheadline)
        
    }
}
struct XCTitle: View {
    let name: String
    var body: some View {
        HStack(alignment: .top) {
            HStack {
                Text(name).font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }.padding(.bottom, 3)
    }
}

struct InspectorView_RUN: View {
    @Environment(\.mainViewCont) private var mainViewCont
    @Environment(\.openURL) private var openURL
    let run: XCRun?
    
    var body: some View {
        VStack {
            if let run = run {
                XCTitle(name: "Run")
                HStack {
                    Text("\(run.name  )")
                    Spacer()
                }
               
                XCLabeledContent(name: "runStatus", value: "\(run.runStatus.rawValue)")
                
                Divider()
                XCTitle(name: "Run")
                
                XCLabeledContent(name: "runNumber", value: "\(run.runNumber)")
                XCLabeledContent(name:"start", value: "\(run.start?.description ?? "" )")
                XCLabeledContent(name:"end", value: "\(run.end?.description ?? "" )")
                XCLabeledContent(name:"endExpected", value: "\(run.endExpected?.description ?? "" )")
                XCLabeledContent(name:"duration", value: "\(run.duration  )")
                XCLabeledContent(name:"Expected", value: "\(run.durationExpected ?? 0 )")
                
                Divider()
                XCTitle(name: "Commit")
                  
                HStack {
                    XCCachedAsyncImage(imageUrl: run.commitActorUserImageUrl , systemName: Image.XCImageName_Account, asCircle: false)
                        .frame(maxHeight: 15)
                    Text(run.commitActorUserName ?? "")
                    Spacer()
                    Button {   if let url = run.commitActorUserLink {  openURL(url)   }    } label: {
                       Label("", systemImage: Image.XCImageName_LinkWeb)
                    }.buttonStyle(.borderless)
                }
                    .onTapGesture {
                        if let url = run.commitActorUserLink {  openURL(url)   }
                    }
                GroupBox {
                    HStack {
                        Text(run.commitMessage)
                        Spacer()
                    }
                    
                }
                HStack {
                    Link(run.brancheName , destination: run.brancheLink ?? URL.gitHubURL())
                    Spacer()
                    Link(run.commitSHA?.prefix(5) ?? "", destination: run.commitLink ?? URL.gitHubURL())
                }

            } else {
                Spacer() 
                ContentUnavailableView("No Selection", systemImage: "") .scaleEffect(0.6)
                Spacer()
            }
        }.padding(8)
    }
}

#Preview {
        InspectorView_RUN(run: XCRun.preview1)
        .frame(width: 265)
        .environment( \.mainViewCont, MainViewCont.preview)
}
