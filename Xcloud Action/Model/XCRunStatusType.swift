import Foundation
import SwiftUI

enum XCRunStatusType: String, Identifiable, Hashable, Codable, Comparable {
    static func < (lhs: XCRunStatusType, rhs: XCRunStatusType) -> Bool {
        lhs.sortOder < rhs.sortOder
    }
    
    var id: String {self.rawValue}

    case RUN
    case ERROR
    case CANCELLED
    case PENDING
    case SUCCESSFULL
    case UNDEFINED
    case PLAY

    static let allItems: [XCRunStatusType] = [.RUN, .ERROR, .CANCELLED, .PENDING, .SUCCESSFULL, .UNDEFINED, .PLAY]
    
    var  sortOder: Int {
        switch (self) {
        case .RUN : return 1
        case .ERROR: return 2
        case .PENDING: return 3
        case .SUCCESSFULL: return 4
        case .UNDEFINED: return 5
        case .CANCELLED:  return 6
        case .PLAY:  return 7
        }
    }
    
    var  systemImage: String {
        switch (self) {
        case .RUN : return "arrow.triangle.2.circlepath.circle"
        case .ERROR: return "xmark.circle"
        case .PENDING: return "timer"
        case .SUCCESSFULL: return "checkmark.circle"
        case .UNDEFINED: return "circle.dotted"
        case .CANCELLED:  return "exclamationmark.octagon"
        case .PLAY:  return "play.circle"
        }
    }
    
    var  systemImageFill: String {
        switch (self) {
        case .RUN : return "arrow.triangle.2.circlepath.circle"
        case .ERROR: return "xmark.circle.fill"
        case .PENDING: return "timer"
        case .SUCCESSFULL: return "checkmark.circle"
        case .UNDEFINED: return "circle.dotted"
        case .CANCELLED:  return "exclamationmark.octagon"
        case .PLAY:  return "play.circle"
        }
    }
    var  imageColor: Color {
        switch (self) {
        case .UNDEFINED : return .gray
        case .RUN : return .blue
        case .ERROR: return .red
        case .PENDING:  return .yellow
        case .SUCCESSFULL:  return .green
        case .CANCELLED: return .yellow
        case .PLAY: return .green
        }
    }

    var isRotating: Bool {
        switch (self) {
        case .RUN : return true
        default : return false
        }
    }
    
    var isRunning: Bool {
        switch (self) {
        case .RUN : return true
        default : return false
        }
    }
    
    static func calState(status: String?, conclusion: String?) -> XCRunStatusType {
        guard let status = status, let conclusion = conclusion else {
            return .UNDEFINED
        }
        
        switch status {
        case "queued", "running", "in_progress":
            return .RUN
        case "completed":
            switch conclusion {
            case "failure", "action_required", "skipped":
                return .ERROR
            case "cancelled", "successful", "success":
                return .SUCCESSFULL
            default:
                print("calState status: \(status) conclusion: \(conclusion)")
            }
        default:
            print("calState status: \(status) conclusion: \(conclusion)")
        }
        
        return .UNDEFINED
    }

    static func calLast( batch: [XCRunStatusType] ) -> XCRunStatusType {

        if batch.isEmpty {
            return .UNDEFINED
        }
        return batch.first ??  .UNDEFINED
    }

    static func calSumm( batch: [XCRunStatusType] ) -> XCRunStatusType {

        if let res =  batch.filter({$0 == .RUN}).first {
            return res
        }

        if let res =  batch.filter({$0 == .PENDING}).first {
            return res
        }

        if let res =  batch.filter({$0 == .SUCCESSFULL}).first {
            return res
        }

        if let res =  batch.filter({$0 == .ERROR}).first {
            return res
        }

        if let res =  batch.filter({$0 == .CANCELLED}).first {
            return res
        }

        if batch.isEmpty {
            return .UNDEFINED
        }
        return    .UNDEFINED
    }
}
