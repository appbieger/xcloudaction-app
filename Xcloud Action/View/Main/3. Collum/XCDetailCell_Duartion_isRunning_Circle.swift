//
//  XCDetailCell_Duartion_isRunning_Circle.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 19.09.23.
//

import SwiftUI

struct XCDetailCell_Duartion_isRunning_Circle : View {
    
    let runEndExpected: Date?
    let runDurationExpected: TimeInterval?
    var runStart: Date? {
        guard let runEndExpected = runEndExpected else { return nil}
        guard let runDurationExpected = runDurationExpected else { return nil}
        return runEndExpected.addingTimeInterval( 0 - runDurationExpected)
    }
    
    @State var progressValue: Double = 0
    let timer =   Timer.publish(every: 5.0, tolerance: 5.5, on: .main, in: .common).autoconnect()
    @State private var showingPopover = false
    var body: some View {
        HStack {
            Circle()
                .stroke(.secondary, lineWidth: 0.5)
                .overlay(
                    PieShape(progress: Double(self.progressValue))
                        .foregroundColor(.secondary.opacity(0.5))
                        .padding(0.5)
                )
                .frame(width: 15)
                .animation(Animation.linear, value: progressValue) // << here !!
                .aspectRatio(contentMode: .fit)
                .task {
                    progressValue = getProgressValue(runStart: runStart, runEndExpected: runEndExpected)
                }
                .onReceive(timer) { _ in
                    progressValue = getProgressValue(runStart: runStart, runEndExpected: runEndExpected)
                }
        }.opacity(0.8)
            .onTapGesture {
                showingPopover = true
            }
        .help("Expected to completed at \(getTimeString(runEndExpected)) (\(Int(100 * progressValue))% done)")
        .popover(isPresented: $showingPopover) {
                   Text("Expected to completed at \(getTimeString(runEndExpected)) (\(Int(100 * progressValue))% done)")
                    //   .font(.headline)
                       .padding()
               }
    }
    
     func getTimeString(_ date: Date? ) -> String {
        guard let date = date else { return "---"}
         
        // ask for the full relative date
        let dateFormatter =  DateFormatter()
        dateFormatter.dateStyle = .none
        dateFormatter.timeStyle = .short

        // get exampleDate relative to the current date
        let relativeDate = dateFormatter.string(from: date)

        return relativeDate
    }
    
    struct PieShape: Shape {
        var progress: Double = 0.0
        
        var animatableData: Double {
            get {
                self.progress
            }
            set {
                self.progress = newValue
            }
        }
        
        private let startAngle: Double = (Double.pi) * 1.5
        private var endAngle: Double {
            // swiftlint:disable:next implicit_getter
            get {
                return self.startAngle + Double.pi * 2 * self.progress
            }
        }
        
        func path(in rect: CGRect) -> Path {
            var path = Path()
            let arcCenter =  CGPoint(x: rect.size.width / 2, y: rect.size.width / 2)
            let radius = rect.size.width / 2
            path.move(to: arcCenter)
            path.addArc(center: arcCenter, radius: radius, startAngle: Angle(radians: startAngle), endAngle: Angle(radians: endAngle), clockwise: false)
            path.closeSubpath()
            return path
        }
    }
    
    func getProgressValue(runStart: Date? , runEndExpected: Date? ) -> Double {
        guard let runStart = runStart else { return 0}
        guard let runEndExpected = runEndExpected else { return 0}
        
        let start = runStart.timeIntervalSince1970
        let now = Date.now.timeIntervalSince1970
        let end = runEndExpected.timeIntervalSince1970
        
        let nowClean = now - start
        let endClen = end - start
        
        let val =  1 / endClen * nowClean
        
        return val
    }
}

#Preview {
    XCDetailCell_Duartion_isRunning_Circle(runEndExpected: Date.now.addingTimeInterval(100), runDurationExpected: 50)
}
