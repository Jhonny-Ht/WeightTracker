//
//  WeightTrackerApp.swift
//  WeightTracker
//
//  Created by Johnny Wu on 8/14/25.
//

import SwiftUI

@main
struct WeightTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
