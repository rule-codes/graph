#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Analyze.closure() builds the closure graph`() throws {
            let analyze = try Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.closure()", expected: 14) {
                Benchmark.consume(analyze.closure())
            }
        }

        @Test
        func `Graph.Sequential.Analyze.hasCycles(from:) over roots runs a topological order`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let roots = [a]
            Self.record("Graph.Sequential.Analyze.hasCycles(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 3) {
                Benchmark.consume(graph.analyze.hasCycles(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.hasCycles(from:) over one root runs a topological order`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            Self.record("Graph.Sequential.Analyze.hasCycles(from: Graph.Node<Tag>)", expected: 3) {
                Benchmark.consume(graph.analyze.hasCycles(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.hasCycles() runs a topological order`() throws {
            let analyze = try Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.hasCycles()", expected: 3) {
                Benchmark.consume(analyze.hasCycles())
            }
        }

        @Test
        func `Graph.Sequential.Analyze.dead(from:) builds the set of unreached nodes`() throws {
            let (graph, _, b, _, _) = try Self.diamond()
            let roots = [b]
            Self.record("Graph.Sequential.Analyze.dead(from:)", expected: 5) {
                Benchmark.consume(graph.analyze.dead(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.reachable(from:) over roots builds the set of reached nodes`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let roots = [a]
            Self.record("Graph.Sequential.Analyze.reachable(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 4) {
                Benchmark.consume(graph.analyze.reachable(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.reachable(from:) over one root builds the set of reached nodes`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            Self.record("Graph.Sequential.Analyze.reachable(from: Graph.Node<Tag>)", expected: 4) {
                Benchmark.consume(graph.analyze.reachable(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.scc(from:) over roots builds the components`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let roots = [a]
            Self.record("Graph.Sequential.Analyze.scc(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 12) {
                Benchmark.consume(graph.analyze.scc(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.scc(from:) over one root builds the components`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            Self.record("Graph.Sequential.Analyze.scc(from: Graph.Node<Tag>)", expected: 12) {
                Benchmark.consume(graph.analyze.scc(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.scc() builds the components of every node`() throws {
            let analyze = try Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.scc()", expected: 10) {
                Benchmark.consume(analyze.scc())
            }
        }

        @Test
        func `Graph.Sequential.Analyze.forest(weight:) sorts the edges`() throws {
            let analyze = try Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.forest(weight:)", expected: 3) {
                Benchmark.consume(analyze.forest { _, _ in 1 })
            }
        }
    }
#endif
