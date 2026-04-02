import SwiftUI

@main
struct HandyApp: App {
    @StateObject private var pipeline = GesturePipeline()

    var body: some Scene {
        MenuBarExtra {
            MenubarView(pipeline: pipeline)
        } label: {
            Image(systemName: pipeline.isRunning ? "hand.raised.fill" : "hand.raised")
        }
    }
}
