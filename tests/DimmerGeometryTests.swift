import Foundation
import CoreGraphics

enum DimmerGeometryTests {
    static func run() -> Bool {
        let cases: [(String, Bool)] = [
            ("clamps strength", DimmerGeometry.clampedOpacity(-1) == 0.15),
            ("keeps valid strength", DimmerGeometry.clampedOpacity(0.55) == 0.55),
            ("converts primary frame", DimmerGeometry.cocoaFrame(
                fromTopLeft: CGRect(x: 10, y: 20, width: 300, height: 200),
                primaryHeight: 900
            ) == CGRect(x: 10, y: 680, width: 300, height: 200)),
            ("subtracts secondary origin", DimmerGeometry.localHole(
                activeFrame: CGRect(x: 1440, y: 100, width: 800, height: 600),
                screenFrame: CGRect(x: 1440, y: 0, width: 1920, height: 1080)
            ) == CGRect(x: 0, y: 100, width: 800, height: 600))
        ]
        for (name, passed) in cases {
            print("\(passed ? "PASS" : "FAIL"): \(name)")
        }
        return cases.allSatisfy { $0.1 }
    }
}
