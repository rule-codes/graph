#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Traverse.first(using:) keeps the graph and the extract`() throws {
            let traverse = try Self.diamond().graph.traverse
            Self.record("Graph.Sequential.Traverse.first(using:)", expected: 0) {
                Benchmark.consume(traverse.first(using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.breadth(from:) over roots allocates the traversal state`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            let roots = [a]
            Self.record("Graph.Sequential.Traverse.First.breadth(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 4) {
                let iterator = first.breadth(from: roots)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.breadth(from:) over one root allocates the traversal state`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            Self.record("Graph.Sequential.Traverse.First.breadth(from: Graph.Node<Tag>)", expected: 4) {
                let iterator = first.breadth(from: a)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.depth(from:) over roots allocates the traversal state`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            let roots = [a]
            Self.record("Graph.Sequential.Traverse.First.depth(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 4) {
                let iterator = first.depth(from: roots)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.depth(from:) over one root allocates the traversal state`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            Self.record("Graph.Sequential.Traverse.First.depth(from: Graph.Node<Tag>)", expected: 4) {
                let iterator = first.depth(from: a)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Traversal.First.Breadth.next() visits the whole graph`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            Self.record("Graph.Traversal.First.Breadth.next()", expected: 5) {
                var iterator = first.breadth(from: a)
                while let element = iterator.next() {
                    Benchmark.consume(element.node)
                }
            }
        }

        @Test
        func `Graph.Traversal.First.Breadth.next(maximumCount:) visits the whole graph`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            Self.record("Graph.Traversal.First.Breadth.next(maximumCount:)", expected: 5) {
                var iterator = first.breadth(from: a)
                while !iterator.next(maximumCount: Cardinal(UInt(1))).isEmpty {}
            }
        }

        @Test
        func `Graph.Traversal.First.Depth.next() visits the whole graph`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            Self.record("Graph.Traversal.First.Depth.next()", expected: 4) {
                var iterator = first.depth(from: a)
                while let element = iterator.next() {
                    Benchmark.consume(element.node)
                }
            }
        }

        @Test
        func `Graph.Traversal.First.Depth.next(maximumCount:) visits the whole graph`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let first = graph.traverse.first(using: .list)
            Self.record("Graph.Traversal.First.Depth.next(maximumCount:)", expected: 4) {
                var iterator = first.depth(from: a)
                while !iterator.next(maximumCount: Cardinal(UInt(1))).isEmpty {}
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(from:using:) over roots builds the order`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let traverse = graph.traverse
            let roots = [a]
            Self.record(
                "Graph.Sequential.Traverse.topological(from: some Swift::Sequence<Graph.Node<Tag>>, using: Graph.Adjacency.Extract<Payload, Tag, Adjacent>)",
                expected: 69
            ) {
                Benchmark.consume(traverse.topological(from: roots, using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(from:using:) over one root builds the order`() throws {
            let (graph, a, _, _, _) = try Self.diamond()
            let traverse = graph.traverse
            Self.record(
                "Graph.Sequential.Traverse.topological(from: Graph.Node<Tag>, using: Graph.Adjacency.Extract<Payload, Tag, Adjacent>)",
                expected: 68
            ) {
                Benchmark.consume(traverse.topological(from: a, using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(using:) builds the order of every node`() throws {
            let traverse = try Self.diamond().graph.traverse
            Self.record("Graph.Sequential.Traverse.topological(using:)", expected: 3) {
                Benchmark.consume(traverse.topological(using: .list))
            }
        }

        @Test
        func `Graph.Traversal.Topological.hasCycles reads the order`() throws {
            let order = try Self.diamond().graph.traverse.topological(using: .list)
            Self.record("Graph.Traversal.Topological.hasCycles", expected: 0) {
                Benchmark.consume(order.hasCycles)
            }
        }

        @Test
        func `Graph.Traversal.Topological.makeIterator() iterates the order`() throws {
            let order = try Self.diamond().graph.traverse.topological(using: .list)
            Self.record("Graph.Traversal.Topological.makeIterator()", expected: 0) {
                Benchmark.consume(order.makeIterator())
            }
        }
    }
#endif
