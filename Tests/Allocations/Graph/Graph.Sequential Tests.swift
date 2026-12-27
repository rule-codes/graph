#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.count reads the array's count`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.count", expected: 0) {
                Benchmark.consume(graph.count)
            }
        }

        @Test
        func `Graph.Sequential.isEmpty reads the array's count`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.isEmpty", expected: 0) {
                Benchmark.consume(graph.isEmpty)
            }
        }

        @Test
        func `Graph.Sequential.subscript(_:) reads a payload`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            Self.record("Graph.Sequential.subscript(_:)", expected: 0) {
                Benchmark.consume(graph[a])
            }
        }

        @Test
        func `Graph.Sequential.subscript(unchecked:) reads a payload`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            Self.record("Graph.Sequential.subscript(unchecked:)", expected: 0) {
                Benchmark.consume(graph[unchecked: a])
            }
        }

        @Test
        func `Graph.Sequential.nodes is a lazy map of a range`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.nodes", expected: 0) {
                for node in graph.nodes {
                    Benchmark.consume(node)
                }
            }
        }

        @Test
        func `Graph.Sequential.analyze(using:) keeps the graph and the extract`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.analyze(using:)", expected: 0) {
                Benchmark.consume(graph.analyze(using: .list))
            }
        }

        @Test
        func `Graph.Sequential.analyze keeps the graph and the list extract`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.analyze", expected: 0) {
                Benchmark.consume(graph.analyze)
            }
        }

        @Test
        func `Graph.Sequential.path(using:) keeps the graph and the extract`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.path(using:)", expected: 0) {
                Benchmark.consume(graph.path(using: .list))
            }
        }

        @Test
        func `Graph.Sequential.path keeps the graph and the list extract`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.path", expected: 0) {
                Benchmark.consume(graph.path)
            }
        }

        @Test
        func `Graph.Sequential.reverse(using:) keeps the graph and the extract`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.reverse(using:)", expected: 0) {
                Benchmark.consume(graph.reverse(using: .list))
            }
        }

        @Test
        func `Graph.Sequential.reverse keeps the graph and the list extract`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.reverse", expected: 0) {
                Benchmark.consume(graph.reverse)
            }
        }

        @Test
        func `Graph.Sequential.transform keeps the graph`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.transform", expected: 0) {
                Benchmark.consume(graph.transform)
            }
        }

        @Test
        func `Graph.Sequential.traverse keeps the graph`() throws {
            let graph = try Self.diamond().graph
            Self.record("Graph.Sequential.traverse", expected: 0) {
                Benchmark.consume(graph.traverse)
            }
        }
    }
#endif
