//
//  ApplicationHandler.swift
//  Bridge
//  test ios 27+ 
//  Created by Main on 10/24/25.
//

import SwiftUI
import UIKit
import Combine
import PartyUI

/// Opens an app via LSApplicationWorkspace and reports failure (useful on new iOS versions
/// where the private API may be restricted or the bundle ID guess is wrong).
@discardableResult
func openViaWorkspace(_ bundleID: String) -> Bool {
    let ok = LSApplicationWorkspace.default().openApplication(withBundleID: bundleID)
    if !ok {
        Alertinator.shared.alert(title: "Couldn't open app", body: "iOS \(UIDevice.current.systemVersion) refused to open \(bundleID). The app may not exist on this iOS version, the bundle ID may differ, or the API may be restricted.")
    }
    return ok
}

func handleApplication(handleType: String, application: String) {
    @Environment(\.openURL) var openURL
    @AppStorage("openWithShortcuts") var openWithShortcuts: Bool = false
    @AppStorage("showFirstTimeAlert") var showFirstTimeAlert: Bool = true
    
    if handleType == "open" {
        if showFirstTimeAlert {
            Alertinator.shared.alert(title: "Notice!", body: "Some apps may not open properly. If an app does not seem to open properly, press the icon in the top right of the toolbar. This will switch between the Shortcuts and in-app method of opening applications.")
            showFirstTimeAlert = false
        } else {
            // i don't like this either, but eh oh well it works
            let bundleID = "com.apple.\(displayAppName(item: application))"
            if !isBridgeSupported() && isApplicationInMainPartition(item: application) {
                openViaWorkspace(bundleID)
            } else {
                if openWithShortcuts {
                    openURL(URL(string: "shortcuts://run-shortcut?name=Bridge&input=Open*\(application)")!)
                } else {
                    openViaWorkspace(bundleID)
                }
            }
        }
    } else if handleType == "export" {
        openURL(URL(string: "shortcuts://run-shortcut?name=Bridge&input=Export*\(application)")!)
    } else if handleType == "openCustomApp" {
        let bundleID = application
        openViaWorkspace(bundleID)
    } else {
        Alertinator.shared.alert(title: "That was NOT supposed to happen.", body: "If you're seeing this, I probably screwed up something.")
    }
}
