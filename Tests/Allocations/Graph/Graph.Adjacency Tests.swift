#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Adjacency.Extract.init(adjacent:) keeps a closure that captures nothing`() {
            Self.record("Graph.Adjacency.Extract.init(adjacent:)", expected: 0) {
                Benchmark.consume(Graph.Adjacency.Extract<List, Counted, [Node]>(adjacent: { $0.adjacent }))
            }
        }

        @Test
        func `Graph.Adjacency.Extract.adjacent(_:) returns the payload's array`() {
            let extract = Graph.Adjacency.Extract<List, Counted, [Node]>.list
            let payload = Self.diamond().graph[Self.diamond().a]
            Self.record("Graph.Adjacency.Extract.adjacent(_:)", expected: 0) {
                Benchmark.consume(extract.adjacent(payload))
            }
        }

        @Test
        func `Graph.Default.list() makes an empty list`() {
            Self.record("Graph.Default.list()", expected: 0) {
                let value: Graph.Default.Value<List> = Graph.Default.list()
                Benchmark.consume(value)
            }
        }

        @Test
        func `Graph.Remappable.Remap.init(adjacent:map:) keeps closures that capture nothing`() {
            Self.record("Graph.Remappable.Remap.init(adjacent:map:)", expected: 0) {
                Benchmark.consume(
                    Graph.Remappable.Remap<List, Counted, [Node]>(
                        adjacent: { $0.adjacent },
                        map: { payload, _ in payload }
                    )
                )
            }
        }

        @Test
        func `Graph.Remappable.Remap.adjacent(_:) returns the payload's array`() {
            let remap = Graph.Remappable.Remap<List, Counted, [Node]>.list
            let payload = Self.diamond().graph[Self.diamond().a]
            Self.record("Graph.Remappable.Remap.adjacent(_:)", expected: 0) {
                Benchmark.consume(remap.adjacent(payload))
            }
        }

        @Test
        func `Graph.Remappable.Remap.map(_:_:) builds a new array`() {
            let remap = Graph.Remappable.Remap<List, Counted, [Node]>.list
            let payload = Self.diamond().graph[Self.diamond().a]
            Self.record("Graph.Remappable.Remap.map(_:_:)", expected: 2) {
                Benchmark.consume(remap.map(payload) { $0 })
            }
        }

        @Test
        func `Graph.Remappable.Remap.extract wraps the adjacent closure`() {
            let remap = Graph.Remappable.Remap<List, Counted, [Node]>.list
            Self.record("Graph.Remappable.Remap.extract", expected: 0) {
                Benchmark.consume(remap.extract)
            }
        }
    }
#endif
