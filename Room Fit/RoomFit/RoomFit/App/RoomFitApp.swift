import SwiftUI

@main
struct RoomFitApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var projectStore = ProjectStore()
    @StateObject private var roomStore = RoomStore()
    @StateObject private var furnitureStore = FurnitureStore()
    @StateObject private var taskStore = TaskStore()
    @StateObject private var photoStore = PhotoStore()
    @StateObject private var recordStore = RecordStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(projectStore)
                .environmentObject(roomStore)
                .environmentObject(furnitureStore)
                .environmentObject(taskStore)
                .environmentObject(photoStore)
                .environmentObject(recordStore)
                .preferredColorScheme(appState.colorScheme)
        }
    }
}
