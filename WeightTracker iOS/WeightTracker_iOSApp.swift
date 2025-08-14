//
//  WeightTracker_iOSApp.swift
//  WeightTracker iOS
//
//  Created by Johnny Wu on 8/14/25.
//

import SwiftUI

@main
struct WeightTracker_iOSApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
