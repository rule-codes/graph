#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Traverse.first(using:) keeps the graph and the extract`() {
            let traverse = Self.diamond().graph.traverse
            Self.record("Graph.Sequential.Traverse.first(using:)", expected: 0) {
                Benchmark.consume(traverse.first(using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.first keeps the graph and the list extract`() {
            let traverse = Self.diamond().graph.traverse
            Self.record("Graph.Sequential.Traverse.first", expected: 0) {
                Benchmark.consume(traverse.first)
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.breadth(from:) over roots allocates the traversal state`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            let roots = [a]
            Self.record("Graph.Sequential.Traverse.First.breadth(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 6) {
                let iterator = first.breadth(from: roots)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.breadth(from:) over one root allocates the traversal state`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            Self.record("Graph.Sequential.Traverse.First.breadth(from: Graph.Node<Tag>)", expected: 5) {
                let iterator = first.breadth(from: a)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.depth(from:) over roots allocates the traversal state`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            let roots = [a]
            Self.record("Graph.Sequential.Traverse.First.depth(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 5) {
                let iterator = first.depth(from: roots)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Sequential.Traverse.First.depth(from:) over one root allocates the traversal state`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            Self.record("Graph.Sequential.Traverse.First.depth(from: Graph.Node<Tag>)", expected: 4) {
                let iterator = first.depth(from: a)
                _ = consume iterator
            }
        }

        @Test
        func `Graph.Traversal.First.Breadth.next() visits the whole graph`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            Self.record("Graph.Traversal.First.Breadth.next()", expected: 6) {
                var iterator = first.breadth(from: a)
                while let element = iterator.next() {
                    Benchmark.consume(element.node)
                }
            }
        }

        @Test
        func `Graph.Traversal.First.Breadth.next(maximumCount:) visits the whole graph`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            Self.record("Graph.Traversal.First.Breadth.next(maximumCount:)", expected: 6) {
                var iterator = first.breadth(from: a)
                while !iterator.next(maximumCount: Cardinal(UInt(1))).isEmpty {}
            }
        }

        @Test
        func `Graph.Traversal.First.Depth.next() visits the whole graph`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            Self.record("Graph.Traversal.First.Depth.next()", expected: 4) {
                var iterator = first.depth(from: a)
                while let element = iterator.next() {
                    Benchmark.consume(element.node)
                }
            }
        }

        @Test
        func `Graph.Traversal.First.Depth.next(maximumCount:) visits the whole graph`() {
            let (graph, a, _, _, _) = Self.diamond()
            let first = graph.traverse.first
            Self.record("Graph.Traversal.First.Depth.next(maximumCount:)", expected: 5) {
                var iterator = first.depth(from: a)
                while !iterator.next(maximumCount: Cardinal(UInt(1))).isEmpty {}
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(from:using:) over roots builds the order`() {
            let (graph, a, _, _, _) = Self.diamond()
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
        func `Graph.Sequential.Traverse.topological(from:using:) over one root builds the order`() {
            let (graph, a, _, _, _) = Self.diamond()
            let traverse = graph.traverse
            Self.record(
                "Graph.Sequential.Traverse.topological(from: Graph.Node<Tag>, using: Graph.Adjacency.Extract<Payload, Tag, Adjacent>)",
                expected: 68
            ) {
                Benchmark.consume(traverse.topological(from: a, using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(using:) builds the order of every node`() {
            let traverse = Self.diamond().graph.traverse
            Self.record("Graph.Sequential.Traverse.topological(using:)", expected: 72) {
                Benchmark.consume(traverse.topological(using: .list))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(from:) over roots builds the order`() {
            let (graph, a, _, _, _) = Self.diamond()
            let traverse = graph.traverse
            let roots = [a]
            Self.record("Graph.Sequential.Traverse.topological(from: some Swift::Sequence<Graph.Node<Tag>>)", expected: 69) {
                Benchmark.consume(traverse.topological(from: roots))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological(from:) over one root builds the order`() {
            let (graph, a, _, _, _) = Self.diamond()
            let traverse = graph.traverse
            Self.record("Graph.Sequential.Traverse.topological(from: Graph.Node<Tag>)", expected: 68) {
                Benchmark.consume(traverse.topological(from: a))
            }
        }

        @Test
        func `Graph.Sequential.Traverse.topological() builds the order of every node`() {
            let traverse = Self.diamond().graph.traverse
            Self.record("Graph.Sequential.Traverse.topological()", expected: 72) {
                Benchmark.consume(traverse.topological())
            }
        }

        @Test
        func `Graph.Traversal.Topological.hasCycles reads the order`() {
            let order = Self.diamond().graph.traverse.topological()
            Self.record("Graph.Traversal.Topological.hasCycles", expected: 0) {
                Benchmark.consume(order.hasCycles)
            }
        }

        @Test
        func `Graph.Traversal.Topological.makeIterator() iterates the order`() {
            let order = Self.diamond().graph.traverse.topological()
            Self.record("Graph.Traversal.Topological.makeIterator()", expected: 0) {
                Benchmark.consume(order.makeIterator())
            }
        }
    }
#endif
