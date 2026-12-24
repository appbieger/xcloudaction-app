//
//  d.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 19.09.23.
//

import Foundation
import SwiftData

protocol ServerFetchStatus {
    var lastFetchStartTime: Date? {get set }
    var lastFetchEndTime: Date? {get set }
    var isFetching: Bool {get set }
    var isFetching_: String? {get set } 
    var fetchError: String? {get set }
    var showFetchingIndicator: Bool { get }
    var isSynced: Bool { get }
}

extension ServerFetchStatus {
    
    mutating func startFetching() {
        lastFetchStartTime = Date.now
        isFetching = true
    }
    
    mutating func stopFetching(_ error: Error? = nil ) {
        lastFetchEndTime =  Date.now
        isFetching = false
        if let error = error {
            handleFetchError(error)
        } else {
            fetchError = nil 
        }
    }
    
    mutating func handleFetchError(_ error: Error ) {
        if let gherror =  error.asGitHubError {
            fetchError = gherror.rawValue
        } else {
            fetchError = error.localizedDescription
        }
    }
    
    var hasError: Bool {
        !(localizedError == nil)
    }
    
    var showFetchingIndicator: Bool {
        isFetching
    }
    
    var isSynced: Bool {
        true
    }
    
    var localizedError: LocalizedError? {
        guard let error = self.fetchError else { return nil}
        if let ghErrro = GitHubError(rawValue: error) {
            return LocalizedAlertError(error:  ghErrro )
        } else {
            return LocalizedAlertError(error:  XCGeneralError(text: error) )
        }
    }
    
    var isFetching: Bool {
        get { isFetching_ == "1"}
        set { isFetching_ = newValue ? "1" : "0"}
       
    }
}

struct XCGeneralError: LocalizedError {
    var text: String
    var errorDescription: String? {
        text
    }
}
