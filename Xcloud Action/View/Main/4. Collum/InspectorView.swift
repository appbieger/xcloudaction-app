import SwiftUI
 
enum InspectorTab: String, Identifiable, CaseIterable {
    var id: String { self.rawValue }
    
    case PROJECT
    case WORKFLOW
    case RUN
    
    var systemName: String {
        switch self {
        case .PROJECT: return Image.XCImageName_Project
        case .WORKFLOW: return Image.XCImageName_Workflow
        case .RUN: return Image.XCImageName_Run
        }
    }
}

struct InspectorView: View {
    @AppStorage("inspectorTabSelection") var inspectorTabSelection: InspectorTab = .RUN
    @Environment(\.mainViewCont) private var mainViewCont
    
    var body: some View {
        VStack {
            Divider()
            HStack(spacing: 15) {
                ForEach(InspectorTab.allCases) { tab in
                    Button {
                        inspectorTabSelection = tab
                        print("df")
                    } label: {
                        Image(systemName: tab.systemName)
                            .foregroundColor( (inspectorTabSelection ==  tab) ? .blue : .secondary )
                    }.buttonStyle(.borderless)
                }
            }
            Divider()
         //   Form{
                switch inspectorTabSelection {
                case .PROJECT: InspectorView_PROJECT(project: mainViewCont.selecedProject)
                case .WORKFLOW: InspectorView_WORKFLOW(workflow: mainViewCont.selecedWorkflow)
                case .RUN: InspectorView_RUN(run: mainViewCont.selecedRun)
                }
           // }
   //         .formStyle(.custom)
          // .formStyle(.columns)
            Spacer()
        }
    }
}

#Preview {
    HStack {
        InspectorView( inspectorTabSelection: .PROJECT)
        InspectorView( inspectorTabSelection: .WORKFLOW)
        InspectorView( inspectorTabSelection: .RUN)
    }
 
        .environment( \.mainViewCont, MainViewCont.preview)
}

/* Text("projectPath \(projectPath ?? "")")
 Text("workflowPath \(workflowPath ?? "")")
 Text("selection \(runPath ?? "")")
 
 
 List{
     Text("path : \(mainViewCont.sideBarPathSelection ?? "")")
     Text("workflowSelection : \(mainViewCont.workflowSelection ?? "")")
     //  Text("runSelection : \(mainViewCont.runSelection ?? "")")
 }
 
 */

struct CustomFormStyle: FormStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.content 
            .font(.caption)
    }
}

extension FormStyle where Self == CustomFormStyle {
    static var custom: CustomFormStyle { .init() }
}
