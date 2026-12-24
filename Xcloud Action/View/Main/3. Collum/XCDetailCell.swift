//
//  XCDetailCell.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 28.08.23.
//

import SwiftUI

struct XCDetailCell_Duartion_isNotRunning: View {
    // Just show run duration
    let duration: TimeInterval
    var body: some View {
        Text( "\( XCRun.runDurationText(duration: duration))")
   
    }
}

struct XCDetailCell_Duartion_Live: View {
    // Just show run duration
    let startDate: Date?
    let currentDateSec : Date
    
    var body: some View {
        Text( "\( XCRun.runDurationText(duration:  currentDateSec.timeIntervalSince(startDate ?? Date(timeIntervalSince1970: 0))))")
    
    }
    
}

struct XCDetailCell_Duartion_isRunning : View {
    
    let start: Date?
 
    @State var currentDateSec = Date.now
    let timerSecount = Timer.publish(every: 1 , tolerance: 0.3, on: .main, in: .common).autoconnect()
    
    var body: some View {
        if  start != nil {
            XCProgressView(startDate: start!, expectedTime: 100)
        } else {
            Text("")
        }
        
      /*  if let duration =  runStartTimestamp?.timeIntervalSince(currentDateSec) {
                    Text( "\( XCRun.runDurationText(runDuration:  0 - duration))")
                .onReceive(timerSecount) { time in  currentDateSec = time   }
                } else {
                    Text( "\( XCRun.runDurationText(runDuration: -1))")
                }
       */
      //
    }
}

struct XCDetailCell_Commit: View {
    let commitActorUserImageUrl: URL?
    let commitMessage: String?
    
    var body: some View {
        HStack {
            XCCachedAsyncImage(imageUrl: commitActorUserImageUrl , systemName: Image.XCImageName_Account, asCircle: false)
                .frame(maxHeight: 15)

            Text("\(  commitMessage ?? "--")") .lineLimit(1)
        }
    }
}

#Preview {
    XCDetailCell_Commit(commitActorUserImageUrl: URL.flutterImage() ,   commitMessage: "df")

}
 
struct XCDetailCell_StatusIcon: View {
    let modelStatus:XCRunStatusType
    
    var body: some View {
        SpinningIcon(imageName:  modelStatus.systemImage,
                     imageColor:  modelStatus.imageColor,
                     isSpinning:  modelStatus.isRotating //
        ).frame(width: 15, height: 15)
    }
}
 
struct XCDetailCell_IconName: View {
    let imageURL: URL?
    let systemName: String
    let name: String
    
    var body: some View {
        HStack {
            XCCachedAsyncImage(imageUrl:imageURL , systemName: systemName, asCircle: false)
                .frame(maxHeight: 15)
            Text( name)
        }
    }
}

struct XCDetailCell_Run: View {
    let runNumber:Int
    
    var body: some View {
        Text((runNumber > 0) ? "#\(runNumber)" : "--")
    }
}

#Preview {
    XCDetailCell_Run(runNumber:23)

}

struct XCDetailCell_Branche: View {
    let brancheName:String
    
    var body: some View {
        Text((brancheName != "") ? "\(brancheName)" : "--")
    }
}

#Preview {
    XCDetailCell_Branche(brancheName : "main")

}

struct XCDetailCell_Date: View {
    let date:Date?
    let currentDate: Date
    
    var body: some View {
        if date ==  nil {
            Text( "--")
        } else {
            Text( "\( XCRun.getTimeString(date:  date ?? currentDate, now: currentDate))")
        }
       
    }
}

#Preview {
    XCDetailCell_Date(date:Date.now , currentDate:Date.now )

}

extension XCRun {
    static func runDurationText(duration: TimeInterval) -> String {
        if  duration < 1 {
            return "--"
        }
         
        let formatter = DateComponentsFormatter()

        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        
        return  formatter.string(from: duration) ?? ""
    }
    
    static func getTimeString(date: Date, now:Date) -> String {

        if (date == now) {
            return "--"
        }

        if now.timeIntervalSince(date) < 60 {
            return "now"
        }

        // ask for the full relative date
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full

        // get exampleDate relative to the current date
        let relativeDate = formatter.localizedString(for: date, relativeTo: now)

        return relativeDate
    }
}

struct XCDetailCell_Project: View {
    let imageURL: URL?
    let projectName: String
    
    var body: some View {
        HStack {
            XCCachedAsyncImage(imageUrl:imageURL , systemName: Image.XCImageName_Project, asCircle: false)
                .frame(maxHeight: 15)
            Text( projectName)
        }
    }
}

#Preview {
    XCDetailCell_Project(imageURL: URL.flutterImage() ,   projectName: "flutter/flutter")

}

struct XCProgressView: View {
    
    let startDate: Date
    
    @State private var now: Date = Date.now
    let expectedTime: TimeInterval

    var offset:TimeInterval {
        Date.now.timeIntervalSince1970 - startDate.timeIntervalSince1970
    }
    
    @State private var downloadAmount:Double = 0
     
    var body: some View {
        ProgressView(  value: downloadAmount, total:  expectedTime + 1)
            .progressViewStyle(BarProgressStyle(height: 15.0))
            .onAppear {
                downloadAmount = offset
            }
            .task {
                            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
             
                                if self.downloadAmount < self.expectedTime {
                                    self.downloadAmount  += 1
                                }
                            }
                        }
    }
}

struct BarProgressStyle: ProgressViewStyle {
 
    var color: Color = .blue
    var height: Double = 20.0
    var labelFontStyle: Font = .body
 
    func makeBody(configuration: Configuration) -> some View {
 
        let progress = configuration.fractionCompleted ?? 0.0
 
        GeometryReader { geometry in
                RoundedRectangle(cornerRadius: 10.0)
                .fill( Color.white.opacity(0.1))
                    .frame(height: height)
                    .frame(width: geometry.size.width)
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10.0)
                            .fill(color)
                            .frame(width: geometry.size.width * progress)
                    }
        }
    }
}
