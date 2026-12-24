import SwiftUI
 
struct InspectorView_WORKFLOW: View {
    @Environment(\.mainViewCont) private var mainViewCont
    
    let workflow: XCWorkflow?
    
    var body: some View {
        VStack {
            if let workflow = workflow {
                XCTitle(name: "workflow")
                XCLabeledContent(name: "Name", value: "\(workflow.name  )")
               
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
    }
}

#Preview {
     
    InspectorView_WORKFLOW(workflow: XCWorkflow.preview1)
        .frame(width: 265) 
        .environment( \.mainViewCont, MainViewCont.preview)
}
