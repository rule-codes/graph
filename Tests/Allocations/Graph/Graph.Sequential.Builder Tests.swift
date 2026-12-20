#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Builder.init(capacity:) allocates the array at its capacity`() {
            let count = Self.diamond().graph.count
            Self.record("Graph.Sequential.Builder.init(capacity:)", expected: 2) {
                Benchmark.consume(Graph.Sequential<Counted, Int>.Builder(capacity: count))
            }
        }

        @Test
        func `Graph.Sequential.Builder.allocate(_:) appends within capacity`() {
            let count = Self.diamond().graph.count
            var builder = Graph.Sequential<Counted, Int>.Builder(capacity: count)
            Self.record("Graph.Sequential.Builder.allocate(_:)", expected: 0) {
                Benchmark.consume(builder.allocate(1))
            }
        }

        @Test
        func `Graph.Sequential.Builder.subscript(_:) reads and writes a payload`() {
            var builder = Graph.Sequential<Counted, Int>.Builder()
            let node = builder.allocate(1)
            Self.record("Graph.Sequential.Builder.subscript(_:)", expected: 0) {
                builder[node] += 1
            }
        }

        @Test
        func `Graph.Sequential.Builder.fill(_:with:) writes a payload`() {
            var builder = Graph.Sequential<Counted, Int>.Builder()
            let node = builder.allocate(1)
            Self.record("Graph.Sequential.Builder.fill(_:with:)", expected: 0) {
                builder.fill(node, with: 2)
            }
        }

        @Test
        func `Graph.Sequential.Builder.placeholder(using:) appends the default within capacity`() {
            let count = Self.diamond().graph.count
            var builder = Graph.Sequential<Counted, Int>.Builder(capacity: count)
            let value = Graph.Default.Value(0)
            Self.record("Graph.Sequential.Builder.placeholder(using:)", expected: 0) {
                Benchmark.consume(builder.placeholder(using: value))
            }
        }

        @Test
        func `Graph.Sequential.Builder.placeholder() appends an empty list within capacity`() {
            let count = Self.diamond().graph.count
            var builder = Graph.Sequential<Counted, List>.Builder(capacity: count)
            Self.record("Graph.Sequential.Builder.placeholder()", expected: 0) {
                Benchmark.consume(builder.placeholder())
            }
        }

        @Test
        func `Graph.Sequential.Builder.build() of a new builder allocates the shared array`() {
            Self.record("Graph.Sequential.Builder.build()", expected: 2) {
                let builder = Graph.Sequential<Counted, Int>.Builder()
                Benchmark.consume(builder.build())
            }
        }

        @Test
        func `Graph.Sequential.Builder.build() of a list builder checks each successor`() {
            Self.record("Graph.Sequential.Builder.build()", expected: 2) {
                let builder = Graph.Sequential<Counted, List>.Builder()
                Benchmark.consume(builder.build())
            }
        }

        @Test
        func `Graph.Sequential.Builder.build(using:) checks each successor`() {
            Self.record("Graph.Sequential.Builder.build(using:)", expected: 2) {
                let builder = Graph.Sequential<Counted, List>.Builder()
                Benchmark.consume(builder.build(using: .list))
            }
        }
    }
#endif
