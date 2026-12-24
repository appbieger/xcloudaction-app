import SwiftUI
import StoreKit

class Store {
    
    static let freeProjects = 3
    static let freeWorkflows = 4
    static let freeRuns = 5
    
    static func processTaskState(_ taskState:EntitlementTaskState<[Product.SubscriptionInfo.Status]>, mainViewCont: MainViewCont) {
        if let value = taskState.value {
            mainViewCont.isPro = !value
                .filter { $0.state != .revoked && $0.state != .expired }
                .isEmpty
        } else {
            mainViewCont.isPro = false
        }
    }
}
