import Foundation
import CoreGraphics

enum DimmerGeometry {
    static func clampedOpacity(_ value: Double) -> Double {
        min(0.85, max(0.15, value))
    }

    static func cocoaFrame(fromTopLeft frame: CGRect, primaryHeight: CGFloat) -> CGRect {
        CGRect(
            x: frame.origin.x,
            y: primaryHeight - frame.origin.y - frame.height,
            width: frame.width,
            height: frame.height
        )
    }

    static func localHole(activeFrame: CGRect?, screenFrame: CGRect) -> CGRect? {
        guard let activeFrame else { return nil }
        let intersection = activeFrame.intersection(screenFrame)
        guard !intersection.isNull, intersection.width > 1, intersection.height > 1 else {
            return nil
        }
        return CGRect(
            x: intersection.minX - screenFrame.minX,
            y: intersection.minY - screenFrame.minY,
            width: intersection.width,
            height: intersection.height
        )
    }

    static func runSelfTests() -> Bool {
        var passed = true
        let cases: [(String, Bool)] = [
            ("opacity clamps low", clampedOpacity(-1) == 0.15),
            ("opacity clamps high", clampedOpacity(2) == 0.85),
            ("opacity keeps middle", clampedOpacity(0.4) == 0.4),
            ("top-left to cocoa", cocoaFrame(fromTopLeft: CGRect(x: 20, y: 30, width: 200, height: 100), primaryHeight: 800)
                == CGRect(x: 20, y: 670, width: 200, height: 100)),
            ("hole calculation", localHole(
                activeFrame: CGRect(x: 100, y: 100, width: 300, height: 200),
                screenFrame: CGRect(x: 0, y: 0, width: 1440, height: 900)
            ) == CGRect(x: 100, y: 100, width: 300, height: 200)),
            ("secondary screen hole", localHole(
                activeFrame: CGRect(x: 1600, y: 100, width: 400, height: 300),
                screenFrame: CGRect(x: 1440, y: 0, width: 1920, height: 1080)
            ) == CGRect(x: 160, y: 100, width: 400, height: 300)),
            ("outside frame has no hole", localHole(
                activeFrame: CGRect(x: 2000, y: 200, width: 100, height: 100),
                screenFrame: CGRect(x: 0, y: 0, width: 1440, height: 900)
            ) == nil)
        ]
        for (name, result) in cases {
            print("\(result ? "PASS" : "FAIL"): \(name)")
            passed = passed && result
        }
        return passed
    }
}
