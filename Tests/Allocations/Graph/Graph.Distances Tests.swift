#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Edge.init(source:target:position:) is in place`() throws {
            let (_, a, b, _, _) = try Self.diamond()
            Self.record("Graph.Edge.init(source:target:position:)", expected: 0) {
                Benchmark.consume(Graph.Edge(source: a, target: b, position: 0))
            }
        }

        @Test
        func `Graph.Distances.subscript(_:) reads the distance`() throws {
            let (graph, a, _, _, d) = try Self.diamond()
            let distances = try graph.path.distances(from: a) { _, _ in 1 }
            Self.record("Graph.Distances.subscript(_:)", expected: 0) {
                Benchmark.consume(distances[d])
            }
        }

        @Test
        func `Graph.Distances.predecessor(of:) reads the edge`() throws {
            let (graph, a, _, _, d) = try Self.diamond()
            let distances = try graph.path.distances(from: a) { _, _ in 1 }
            Self.record("Graph.Distances.predecessor(of:)", expected: 0) {
                Benchmark.consume(distances.predecessor(of: d))
            }
        }

        @Test
        func `Graph.Distances.path(to:) builds the path`() throws {
            let (graph, a, _, _, d) = try Self.diamond()
            let distances = try graph.path.distances(from: a) { _, _ in 1 }
            Self.record("Graph.Distances.path(to:)", expected: 2) {
                Benchmark.consume(distances.path(to: d))
            }
        }

        @Test
        func `Graph.Forest.isTree reads the number of trees`() throws {
            let forest = try Self.diamond().graph.analyze.forest { _, _ in 1 }
            Self.record("Graph.Forest.isTree", expected: 0) {
                Benchmark.consume(forest.isTree)
            }
        }
    }
#endif
