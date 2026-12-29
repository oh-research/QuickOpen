import AppKit
import SwiftUI

struct MenuBarView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Toggle("Enable", isOn: Binding(
            get: { coordinator.state.isEnabled },
            set: { coordinator.setEnabled($0) }
        ))

        Divider()

        Button("Settings...") {
            openAndActivateWindow(id: "settings", title: "QuickOpen Settings")
        }
        .keyboardShortcut(",")

        Button("How to Use...") {
            openAndActivateWindow(id: "setup", title: "QuickOpen Setup")
        }

        Button("About QuickOpen") {
            openAndActivateWindow(id: "about", title: "About QuickOpen")
        }

        Divider()

        Button("Quit QuickOpen") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }

    /// LSUIElement apps don't get foreground focus just by opening a
    /// window. Activating after openWindow brings the app forward, and
    /// the async hop lets SwiftUI finish building the NSWindow before we
    /// move it onto the screen the user is currently on.
    private func openAndActivateWindow(id: String, title: String) {
        openWindow(id: id)
        NSApp.activate(ignoringOtherApps: true)
        SwiftUIWindowPositioner.centerOnMouseScreen(title: title)
    }
}

@MainActor
enum SwiftUIWindowPositioner {
    static func centerOnMouseScreen(title: String) {
        DispatchQueue.main.async {
            guard let window = NSApp.windows.first(where: { $0.title == title })
            else { return }
            window.centerOnMouseScreen()
            window.makeKeyAndOrderFront(nil)
        }
    }
}

extension NSScreen {
    static var withMouse: NSScreen? {
        let mouseLocation = NSEvent.mouseLocation
        return NSScreen.screens.first { $0.frame.contains(mouseLocation) }
            ?? NSScreen.main
    }
}

extension NSWindow {
    func centerOnMouseScreen() {
        guard let screen = NSScreen.withMouse else {
            center()
            return
        }
        let visible = screen.visibleFrame
        let size = frame.size
        let origin = NSPoint(
            x: visible.midX - size.width / 2,
            y: visible.midY - size.height / 2
        )
        setFrameOrigin(origin)
    }
}
