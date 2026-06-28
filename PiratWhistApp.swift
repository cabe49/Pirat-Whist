import SwiftData
import SwiftUI

@main
struct PiratWhistApp: App {
    let container: ModelContainer = {
        let schema = Schema([
            Game.self,
            Round.self,
            Player.self
        ])

        let config = ModelConfiguration(
            "PiratWhist",
            schema: schema
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [config]
            )
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            Game.self,
            Round.self,
            Player.self
        ], inMemory: true)
}
