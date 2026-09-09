import SwiftUI
import AppCoordination

@main
struct NameItApp: App {
    var body: some Scene {
        WindowGroup {
            RootComposer.make()
        }
    }
}
