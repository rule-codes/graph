#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Path.exists(from:to:) searches breadth first`() {
            let (graph, a, _, _, d) = Self.diamond()
            let path = graph.path
            Self.record("Graph.Sequential.Path.exists(from:to:)", expected: 4) {
                Benchmark.consume(path.exists(from: a, to: d))
            }
        }

        @Test
        func `Graph.Sequential.Path.shortest(from:to:) builds the path`() {
            let (graph, a, _, _, d) = Self.diamond()
            let path = graph.path
            Self.record("Graph.Sequential.Path.shortest(from:to:)", expected: 9) {
                Benchmark.consume(path.shortest(from: a, to: d))
            }
        }

        @Test
        func `Graph.Sequential.Path.weighted(from:to:weight:) builds the path`() {
            let (graph, a, _, _, d) = Self.diamond()
            let path = graph.path
            Self.record("Graph.Sequential.Path.weighted(from:to:weight:)", expected: 5) {
                Benchmark.consume(Result { try path.weighted(from: a, to: d) { _, _ in 1 } })
            }
        }

        @Test
        func `Graph.Sequential.Path.distances(from:weight:) reaches every node`() {
            let (graph, a, _, _, _) = Self.diamond()
            let path = graph.path
            Self.record("Graph.Sequential.Path.distances(from:weight:)", expected: 3) {
                Benchmark.consume(Result { try path.distances(from: a) { _, _ in 1 } })
            }
        }

        @Test
        func `Graph.Sequential.Reverse.reversed() builds the reversed graph`() {
            let reverse = Self.diamond().graph.reverse
            Self.record("Graph.Sequential.Reverse.reversed()", expected: 8) {
                Benchmark.consume(reverse.reversed())
            }
        }

        @Test
        func `Graph.Sequential.Reverse.reachable(to:) builds the set of nodes that reach the target`() {
            let (graph, _, _, _, d) = Self.diamond()
            let reverse = graph.reverse
            Self.record("Graph.Sequential.Reverse.reachable(to:)", expected: 17) {
                Benchmark.consume(reverse.reachable(to: d))
            }
        }

        @Test
        func `Graph.Sequential.Transform.payloads(_:) builds a graph of new payloads`() {
            let transform = Self.diamond().graph.transform
            Self.record("Graph.Sequential.Transform.payloads(_:)", expected: 3) {
                Benchmark.consume(transform.payloads { $0.adjacent.count })
            }
        }

        @Test
        func `Graph.Sequential.Transform.subgraph(inducedBy:using:) builds the induced graph`() {
            let (graph, a, b, _, _) = Self.diamond()
            let transform = graph.transform
            Self.record("Graph.Sequential.Transform.subgraph(inducedBy:using:)", expected: 13) {
                Benchmark.consume(transform.subgraph(inducedBy: Self.nodes(a, b), using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Transform.subgraph(inducedBy:) builds the induced graph`() {
            let (graph, a, b, _, _) = Self.diamond()
            let transform = graph.transform
            Self.record("Graph.Sequential.Transform.subgraph(inducedBy:)", expected: 13) {
                Benchmark.consume(transform.subgraph(inducedBy: Self.nodes(a, b)))
            }
        }
    }
#endif
