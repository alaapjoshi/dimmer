import AppKit
import CoreGraphics
import Darwin

private final class DimmerView: NSView {
    var hole: CGRect?
    var opacity: CGFloat

    init(opacity: CGFloat) {
        self.opacity = opacity
        super.init(frame: .zero)
        wantsLayer = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let context = NSGraphicsContext.current else { return }
        context.saveGraphicsState()
        NSColor.black.withAlphaComponent(opacity).setFill()
        NSBezierPath(rect: bounds).fill()
        if let hole, hole.width > 1, hole.height > 1 {
            context.cgContext.setBlendMode(.clear)
            NSBezierPath(rect: hole).fill()
        }
        context.restoreGraphicsState()
    }
}

private final class OverlayManager {
    private var panels: [NSScreen: NSPanel] = [:]
    private var dimmed = true
    private var opacity: CGFloat = 0.5

    func setEnabled(_ enabled: Bool) {
        dimmed = enabled
        refresh()
    }

    func setOpacity(_ opacity: Double) {
        self.opacity = CGFloat(DimmerGeometry.clampedOpacity(opacity))
        refresh()
    }

    func refresh() {
        let screenIDs = Set(NSScreen.screens.map(\.localizedName))
        for (screen, panel) in panels where !screenIDs.contains(screen.localizedName) {
            panel.orderOut(nil)
            panels.removeValue(forKey: screen)
        }

        let primaryHeight = NSScreen.screens.first?.frame.height ?? NSScreen.main?.frame.height ?? 900
        let activeTopLeft = activeWindowFrame(primaryHeight: primaryHeight)

        for screen in NSScreen.screens {
            let panel: NSPanel
            if let existing = panels[screen] {
                panel = existing
            } else {
                panel = NSPanel(
                    contentRect: screen.frame,
                    styleMask: [.borderless, .nonactivatingPanel],
                    backing: .buffered,
                    defer: false
                )
                panel.isOpaque = false
                panel.hasShadow = false
                panel.backgroundColor = .clear
                panel.ignoresMouseEvents = true
                panel.level = .screenSaver
                panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .stationary]
                panel.animationBehavior = .none
                panel.contentView = DimmerView(opacity: opacity)
                panels[screen] = panel
            }

            panel.setFrame(screen.frame, display: true)
            guard let view = panel.contentView as? DimmerView else { continue }
            view.opacity = opacity
            view.hole = dimmed ? DimmerGeometry.localHole(
                activeFrame: activeTopLeft,
                screenFrame: screen.frame
            ) : nil
            view.needsDisplay = true

            if dimmed {
                panel.orderFrontRegardless()
            } else {
                panel.orderOut(nil)
            }
        }
    }

    private func activeWindowFrame(primaryHeight: CGFloat) -> CGRect? {
        guard let frontmostPID = NSWorkspace.shared.frontmostApplication?.processIdentifier,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]
        else {
            return nil
        }

        let ownPID = ProcessInfo.processInfo.processIdentifier
        for window in windows {
            guard let pidNumber = window[kCGWindowOwnerPID as String] as? NSNumber,
                  pidNumber.int32Value == frontmostPID,
                  pidNumber.int32Value != ownPID,
                  let layer = window[kCGWindowLayer as String] as? NSNumber,
                  layer.intValue == 0,
                  let bounds = window[kCGWindowBounds as String] as? [String: NSNumber]
            else {
                continue
            }

            let topLeft = CGRect(
                x: bounds["X"]?.doubleValue ?? 0,
                y: bounds["Y"]?.doubleValue ?? 0,
                width: bounds["Width"]?.doubleValue ?? 0,
                height: bounds["Height"]?.doubleValue ?? 0
            )
            if topLeft.width >= 40 && topLeft.height >= 40 {
                return DimmerGeometry.cocoaFrame(fromTopLeft: topLeft, primaryHeight: primaryHeight)
            }
        }
        return nil
    }
}

private final class DimmerSliderRow: NSView {
    let slider: NSSlider
    let label: NSTextField

    init(value: Double) {
        slider = NSSlider(value: value, minValue: 15, maxValue: 85, target: nil, action: nil)
        label = NSTextField(labelWithString: "Dim strength")
        super.init(frame: NSRect(x: 0, y: 0, width: 270, height: 42))
        label.frame = NSRect(x: 12, y: 22, width: 246, height: 16)
        slider.frame = NSRect(x: 12, y: 2, width: 246, height: 20)
        slider.isContinuous = true
        addSubview(label)
        addSubview(slider)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

@main
struct DimmerApp {
    static func main() {
        if CommandLine.arguments.contains("--selftest") {
            let passed = DimmerGeometry.runSelfTests()
            exit(passed ? 0 : 1)
        }

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = DimmerAppDelegate()
        app.delegate = delegate
        app.run()
    }
}

private final class DimmerAppDelegate: NSObject, NSApplicationDelegate {
    private let overlays = OverlayManager()
    private var statusItem: NSStatusItem?
    private var toggleItem: NSMenuItem?
    private var timer: Timer?
    private var enabled = true
    private let defaults = UserDefaults.standard

    func applicationDidFinishLaunching(_ notification: Notification) {
        enabled = defaults.object(forKey: "DimmerEnabled") as? Bool ?? true
        let storedStrength = defaults.object(forKey: "DimmerStrength") as? Double ?? 50
        let strength = DimmerGeometry.clampedOpacity(storedStrength / 100)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "circle.lefthalf.filled", accessibilityDescription: "Dimmer")
                ?? NSImage(named: NSImage.Name("NSStatusAvailable"))
            button.image?.isTemplate = true
        }

        let menu = NSMenu()
        toggleItem = NSMenuItem(title: enabled ? "Disable Dimming" : "Enable Dimming", action: #selector(toggle), keyEquivalent: "")
        toggleItem?.target = self
        menu.addItem(toggleItem!)
        menu.addItem(.separator())

        let row = DimmerSliderRow(value: storedStrength)
        row.slider.target = self
        row.slider.action = #selector(sliderChanged(_:))
        let sliderItem = NSMenuItem()
        sliderItem.view = row
        menu.addItem(sliderItem)

        statusItem?.menu = menu
        overlays.setOpacity(strength)
        overlays.setEnabled(enabled)

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.overlays.refresh()
        }
        timer?.tolerance = 0.05

        NotificationCenter.default.addObserver(
            forName: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.overlays.refresh()
        }
    }

    @objc private func toggle() {
        enabled.toggle()
        defaults.set(enabled, forKey: "DimmerEnabled")
        toggleItem?.title = enabled ? "Disable Dimming" : "Enable Dimming"
        overlays.setEnabled(enabled)
    }

    @objc private func sliderChanged(_ sender: NSSlider) {
        let value = sender.doubleValue
        defaults.set(value, forKey: "DimmerStrength")
        overlays.setOpacity(value / 100)
    }
}
