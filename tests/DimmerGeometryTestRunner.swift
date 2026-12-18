import Darwin

@main
struct DimmerGeometryTestRunner {
    static func main() {
        exit(DimmerGeometryTests.run() ? 0 : 1)
    }
}
