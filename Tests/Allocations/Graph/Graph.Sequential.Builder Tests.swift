#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Testing

    extension Allocations {
        @Test
        func `Graph.Sequential.Builder.init(capacity:) allocates the array at its capacity`() throws {
            let count = try Self.diamond().graph.count
            Self.record("Graph.Sequential.Builder.init(capacity:)", expected: 1) {
                Benchmark.consume(Graph.Sequential<Counted, Int>.Builder(capacity: .init(clamping: count.retag(Int.self))))
            }
        }

        @Test
        func `Graph.Sequential.Builder.allocate(_:) appends within capacity`() throws {
            let count = try Self.diamond().graph.count
            var builder = Graph.Sequential<Counted, Int>.Builder(capacity: .init(clamping: count.retag(Int.self)))
            Self.record("Graph.Sequential.Builder.allocate(_:)", expected: 0) {
                Benchmark.consume(builder.allocate(1))
            }
        }

        @Test
        func `Graph.Sequential.Builder.subscript(_:) reads a payload`() {
            var builder = Graph.Sequential<Counted, Int>.Builder()
            let node = builder.allocate(1)
            Self.record("Graph.Sequential.Builder.subscript(_:)", expected: 0) {
                Benchmark.consume(builder[node])
            }
        }

        @Test
        func `Graph.Sequential.Builder.subscript(unchecked:) reads and writes a payload`() {
            var builder = Graph.Sequential<Counted, Int>.Builder()
            let node = builder.allocate(1)
            Self.record("Graph.Sequential.Builder.subscript(unchecked:)", expected: 0) {
                builder[unchecked: node] += 1
            }
        }

        @Test
        func `Graph.Sequential.Builder.fill(_:with:) writes a payload`() throws {
            var builder = Graph.Sequential<Counted, Int>.Builder()
            let node = builder.allocate(1)
            Self.record("Graph.Sequential.Builder.fill(_:with:)", expected: 0) {
                do throws(Graph.Sequential<Counted, Int>.Builder.Error) {
                    try builder.fill(node, with: 2)
                } catch {}
            }
        }

        @Test
        func `Graph.Sequential.Builder.placeholder(using:) appends the default within capacity`() throws {
            let count = try Self.diamond().graph.count
            var builder = Graph.Sequential<Counted, Int>.Builder(capacity: .init(clamping: count.retag(Int.self)))
            let value = Graph.Default.Value(0)
            Self.record("Graph.Sequential.Builder.placeholder(using:)", expected: 0) {
                Benchmark.consume(builder.placeholder(using: value))
            }
        }

        @Test
        func `Graph.Sequential.Builder.placeholder() appends an empty list within capacity`() throws {
            let count = try Self.diamond().graph.count
            var builder = Graph.Sequential<Counted, List>.Builder(capacity: .init(clamping: count.retag(List.self)))
            Self.record("Graph.Sequential.Builder.placeholder()", expected: 0) {
                Benchmark.consume(builder.placeholder())
            }
        }

        @Test
        func `Graph.Sequential.Builder.build() of a new builder allocates the shared array`() {
            Self.record("Graph.Sequential.Builder.build()", expected: 0) {
                let builder = Graph.Sequential<Counted, Int>.Builder()
                Benchmark.consume(builder.build())
            }
        }

        @Test
        func `Graph.Sequential.Builder.build() of a list builder checks each successor`() throws {
            Self.record("Graph.Sequential.Builder.build() where Payload == Graph.Adjacency.List<Tag>", expected: 0) {
                let builder = Graph.Sequential<Counted, List>.Builder()
                do throws(Graph.Sequential<Counted, List>.Builder.Error) {
                    Benchmark.consume(try builder.build())
                } catch {}
            }
        }

        @Test
        func `Graph.Sequential.Builder.build(using:) checks each successor`() throws {
            Self.record("Graph.Sequential.Builder.build(using:)", expected: 0) {
                let builder = Graph.Sequential<Counted, List>.Builder()
                do throws(Graph.Sequential<Counted, List>.Builder.Error) {
                    Benchmark.consume(try builder.build(using: .list))
                } catch {}
            }
        }
    }
#endif
