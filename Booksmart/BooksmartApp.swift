import SwiftUI

@main
struct BooksmartApp: App {
    let persistenceController: PersistenceController
    
    init() {
        // Use testing persistence controller when running UI tests
        if CommandLine.arguments.contains("--uitesting") {
            persistenceController = PersistenceController.testing
        } else {
            persistenceController = PersistenceController.shared
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}