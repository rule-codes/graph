#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Builder.init() allocates the shared array it keeps`() {
            Self.record("Graph.Sequential.Builder.init()", expected: 2) {
                Benchmark.consume(Graph.Sequential<Int, Int>.Builder())
            }
        }
    }
#endif
