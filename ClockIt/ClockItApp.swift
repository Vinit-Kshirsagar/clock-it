import AppKit
import SwiftUI

@main
struct ClockItApp: App {
    @StateObject private var model = StudioModel()

    var body: some Scene {
        WindowGroup("Clock It") {
            StudioView()
                .environmentObject(model)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1120, height: 820)

        Settings {
            SettingsView()
                .environmentObject(model)
        }

        MenuBarExtra("Clock It", systemImage: "clock") {
            Button("Open Studio") {
                NSApp.activate(ignoringOtherApps: true)
                NSApp.windows.first?.makeKeyAndOrderFront(nil)
            }
            Button("Refresh Wallpaper") {
                model.refreshWallpaper()
            }
            Button("Update Desktop Widget") {
                model.publishToWidget()
            }
            Divider()
            Button("Quit Clock It") {
                NSApp.terminate(nil)
            }
        }
    }
}
