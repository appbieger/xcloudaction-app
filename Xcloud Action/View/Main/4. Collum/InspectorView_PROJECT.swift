import SwiftUI
 
struct InspectorView_PROJECT: View {
  @Environment(\.mainViewCont) private var mainViewCont
    @Environment(\.openURL) private var openURL
    @State var localizedError: Swift.Error?
  let project: XCProject?
  
  var body: some View {
      VStack(alignment: .leading) {
          if let project = project {
              XCTitle(name: "Project")
               
              HStack {
                  XCCachedAsyncImage(imageUrl: project.image, systemName: Image.XCImageName_Project , asCircle: false)
                      .frame(width: 33, height: 33)
                  Text("\(project.name )")
                 
                  Spacer()
                  ProgressView()
                      .controlSize(.small)
                      .opacity(project.showFetchingIndicator ? 1.0 : 0.0)
                  
                  Button(" ", systemImage: Image.XCImageName_ERROR, action: {
                      localizedError = project.localizedError
                  })
                   .buttonStyle(.borderless)
                   .opacity(project.hasError ? 1.0 : 0.0)
                  
                  VStack {
                      Button {   if let url = project.link {  openURL(url)   }    } label: {
                         Label("", systemImage: Image.XCImageName_LinkWeb)
                      }
                  }
                  .buttonStyle(.borderless)
              }
               
              Divider()
              if project.workflows.count > 0 {
                  XCTitle(name: "Workflows")
                  
                  XCLabeledContent(name: "Workflows", value: "\(project.workflows.count)")
              }
           
              Spacer()
              Button {
                  print("Fetch \(project.path)")
                  mainViewCont.fetchServerProject(project.path)
              } label: {
                  Label("Start syncronising", systemImage: Image.XCImageName_REFRESH)
              }.buttonStyle(.borderless)
                  .foregroundColor(.blue)
              Divider()
              Button {
                  print("Remove \(project.path)")
                  mainViewCont.removeServerProject(project.path)
                  
              } label: {
                  Label("Remove from App", systemImage: Image.XCImageName_REMOVE)
              }.buttonStyle(.borderless)
                  .foregroundColor(.red.opacity(0.8))
              
            /*  XCLabeledContent(name: "runStatus", value: "\(run.runStatus.rawValue)")
              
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
              XCLabeledContent(name:"Message", value: "\(run.commitMessage )")
              XCLabeledContent(name:"branche", value: "\(run.brancheName )")
              XCLabeledContent(name:"SHA", value: "\(run.commitSHA ?? "")")
              XCLabeledContent(name:"UserName", value: "\(run.commitActorUserName ?? "")")
              XCLabeledContent(name:"UserLink", value: "\(run.commitActorUserLink?.absoluteString ?? "")")
              XCLabeledContent(name:"UserLink", value: "\(run.commitActorUserImageUrl?.absoluteString ?? "")")
             */
          } else {
              
              Spacer()
           
              ContentUnavailableView("No Selection", systemImage: "") .scaleEffect(0.6)
              Spacer()
          }
      }.padding(8)
          .errorAlert(error: $localizedError)
  }
}

#Preview {
    InspectorView_PROJECT(project: XCProject.preview1)
      .frame(width: 265)
      .environment( \.mainViewCont, MainViewCont.preview)
}
 
