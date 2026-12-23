#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Analyze.closure() builds the closure graph`() {
            let analyze = Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.closure()", expected: 16) {
                Benchmark.consume(analyze.closure())
            }
        }

        @Test
        func `Graph.Sequential.Analyze.hasCycles(from:) over roots runs a topological order`() {
            let (graph, a, _, _, _) = Self.diamond()
            let roots = [a]
            Self.record("Graph.Sequential.Analyze.hasCycles(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 69) {
                Benchmark.consume(graph.analyze.hasCycles(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.hasCycles(from:) over one root runs a topological order`() {
            let (graph, a, _, _, _) = Self.diamond()
            Self.record("Graph.Sequential.Analyze.hasCycles(from: Graph.Node<Tag>)", expected: 68) {
                Benchmark.consume(graph.analyze.hasCycles(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.hasCycles() runs a topological order`() {
            let analyze = Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.hasCycles()", expected: 72) {
                Benchmark.consume(analyze.hasCycles())
            }
        }

        @Test
        func `Graph.Sequential.Analyze.dead(from:) builds the set of unreached nodes`() {
            let (graph, _, b, _, _) = Self.diamond()
            let roots = [b]
            Self.record("Graph.Sequential.Analyze.dead(from:)", expected: 8) {
                Benchmark.consume(graph.analyze.dead(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.reachable(from:) over roots builds the set of reached nodes`() {
            let (graph, a, _, _, _) = Self.diamond()
            let roots = [a]
            Self.record("Graph.Sequential.Analyze.reachable(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 6) {
                Benchmark.consume(graph.analyze.reachable(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.reachable(from:) over one root builds the set of reached nodes`() {
            let (graph, a, _, _, _) = Self.diamond()
            Self.record("Graph.Sequential.Analyze.reachable(from: Graph.Node<Tag>)", expected: 6) {
                Benchmark.consume(graph.analyze.reachable(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.scc(from:) over roots builds the components`() {
            let (graph, a, _, _, _) = Self.diamond()
            let roots = [a]
            Self.record("Graph.Sequential.Analyze.scc(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 14) {
                Benchmark.consume(graph.analyze.scc(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.scc(from:) over one root builds the components`() {
            let (graph, a, _, _, _) = Self.diamond()
            Self.record("Graph.Sequential.Analyze.scc(from: Graph.Node<Tag>)", expected: 14) {
                Benchmark.consume(graph.analyze.scc(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Analyze.scc() builds the components of every node`() {
            let analyze = Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.scc()", expected: 12) {
                Benchmark.consume(analyze.scc())
            }
        }

        @Test
        func `Graph.Sequential.Analyze.forest(weight:) sorts the edges`() {
            let analyze = Self.diamond().graph.analyze
            Self.record("Graph.Sequential.Analyze.forest(weight:)", expected: 3) {
                Benchmark.consume(analyze.forest { _, _ in 1 })
            }
        }
    }
#endif
