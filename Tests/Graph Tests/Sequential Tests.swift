import Cardinal
import Graph
import Ordinal
import Set_Ordered
import Storage
import Tagged
import Testing

private enum Fixture {}

private struct TestPayload: Sendable {
    let name: String
    let successors: [Graph.Node<Fixture>]
}

extension TestPayload {

    static var extract: Graph.Adjacency.Extract<TestPayload, Fixture, [Graph.Node<Fixture>]> {
        Graph.Adjacency.Extract { $0.successors }
    }

    static var defaultValue: Graph.Default.Value<TestPayload> {
        Graph.Default.Value(TestPayload(name: "hole", successors: []))
    }
}

extension Graph {
    @Suite
    struct Construction {
        @Test
        func `Empty graph has zero count`() {
            let builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            let graph = builder.build()

            #expect(graph.count == 0)
            #expect(graph.isEmpty)
        }

        @Test
        func `Single node graph`() {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            let node = builder.allocate(TestPayload(name: "A", successors: []))
            let graph = builder.build()

            #expect(graph.count == 1)
            #expect(!graph.isEmpty)
            #expect(graph[node]?.name == "A")
        }

        @Test
        func `Multiple nodes preserve order`() {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            let a = builder.allocate(TestPayload(name: "A", successors: []))
            let b = builder.allocate(TestPayload(name: "B", successors: []))
            let c = builder.allocate(TestPayload(name: "C", successors: []))
            let graph = builder.build()

            #expect(graph.count == 3)
            #expect(graph[a]?.name == "A")
            #expect(graph[b]?.name == "B")
            #expect(graph[c]?.name == "C")
        }

        @Test
        func `Nodes iteration`() {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            _ = builder.allocate(TestPayload(name: "A", successors: []))
            _ = builder.allocate(TestPayload(name: "B", successors: []))
            _ = builder.allocate(TestPayload(name: "C", successors: []))
            let graph = builder.build()

            var names: [String] = []
            for node in graph.nodes {
                names.append(graph[unchecked: node].name)
            }
            #expect(names == ["A", "B", "C"])
        }
    }
}

extension Graph {
    @Suite
    struct Building {
        @Test
        func `Builder with capacity`() {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder(capacity: .init(clamping: 10))
            _ = builder.allocate(TestPayload(name: "A", successors: []))
            #expect(builder.count == 1)
        }

        @Test
        func `Builder refuses a capacity whose bytes do not fit`() {
            #expect(throws: (any Swift.Error).self) {
                _ = try Graph.Sequential<Fixture, TestPayload>.Builder(capacity: .init(Tagged<TestPayload, Cardinal>(UInt.max))).count
            }
        }

        @Test
        func `Builder subscript access`() {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            let node = builder.allocate(TestPayload(name: "A", successors: []))
            #expect(builder[node]?.name == "A")

            builder[unchecked: node] = TestPayload(name: "Updated", successors: [])
            #expect(builder[node]?.name == "Updated")
        }

        @Test
        func `Hole allocation and fill`() throws {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            let hole = builder.placeholder(using: TestPayload.defaultValue)
            #expect(builder[hole]?.name == "hole")

            try builder.fill(hole, with: TestPayload(name: "Filled", successors: []))
            #expect(builder[hole]?.name == "Filled")
        }

        @Test
        func `Forward reference via holes`() throws {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()

            let a = builder.placeholder(using: TestPayload.defaultValue)
            let b = builder.allocate(TestPayload(name: "B", successors: [a]))

            try builder.fill(a, with: TestPayload(name: "A", successors: [b]))

            let graph = builder.build()

            #expect(graph[a]?.name == "A")
            #expect(graph[b]?.name == "B")
            #expect(graph[a]?.successors == [b])
            #expect(graph[b]?.successors == [a])
        }

        @Test
        func `Checked build accepts in-range successors`() throws {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()

            let a = builder.placeholder(using: TestPayload.defaultValue)
            let b = builder.allocate(TestPayload(name: "B", successors: [a]))
            try builder.fill(a, with: TestPayload(name: "A", successors: [b, a]))

            let graph = try builder.build(using: TestPayload.extract)

            #expect(graph.count == 2)
            #expect(graph[a]?.successors == [b, a])
        }

        @Test
        func `Checked build names the edge to a node that is not there`() {
            let (first, outside) = (Graph.Node<Fixture>(_unchecked: Ordinal(0)), Graph.Node<Fixture>(_unchecked: Ordinal(1)))
            let edge = Graph.Edge(source: first, target: outside, position: 1)
            #expect(throws: Graph.Sequential<Fixture, TestPayload>.Builder.Error.dangling(edge)) {
                var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
                _ = builder.allocate(TestPayload(name: "A", successors: [first, outside]))
                _ = try builder.build(using: TestPayload.extract)
            }
        }

        @Test
        func `Adjacency list build names the edge to a node that is not there`() {
            let (first, outside) = (Graph.Node<Fixture>(_unchecked: Ordinal(0)), Graph.Node<Fixture>(_unchecked: Ordinal(1)))
            let edge = Graph.Edge(source: first, target: outside, position: 0)
            #expect(throws: Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder.Error.dangling(edge)) {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()
                _ = builder.allocate(Graph.Adjacency.List(adjacent: [outside]))
                _ = try builder.build()
            }
        }

        @Test
        func `A node past the end has no payload and cannot be filled`() {
            var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
            _ = builder.allocate(TestPayload(name: "A", successors: []))
            let outside = Graph.Node<Fixture>(_unchecked: Ordinal(1))

            #expect(builder[outside] == nil)
            #expect(throws: Graph.Sequential<Fixture, TestPayload>.Builder.Error.absent(outside)) {
                try builder.fill(outside, with: TestPayload(name: "B", successors: []))
            }
            #expect(builder.count == 1)
            #expect(builder.build()[outside] == nil)
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `An unchecked read of a graph stops past its last node`() async {
                await #expect(processExitsWith: .failure) {
                    var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
                    _ = builder.allocate(TestPayload(name: "A", successors: []))
                    _ = builder.build()[unchecked: Graph.Node<Fixture>(_unchecked: Ordinal(1))]
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `An unchecked read of a builder stops past its last node`() async {
                await #expect(processExitsWith: .failure) {
                    var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
                    _ = builder.allocate(TestPayload(name: "A", successors: []))
                    _ = builder[unchecked: Graph.Node<Fixture>(_unchecked: Ordinal(1))]
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `An unchecked write to a builder stops past its last node`() async {
                await #expect(processExitsWith: .failure) {
                    var builder = Graph.Sequential<Fixture, TestPayload>.Builder()
                    _ = builder.allocate(TestPayload(name: "A", successors: []))
                    builder[unchecked: Graph.Node<Fixture>(_unchecked: Ordinal(1))] = TestPayload(name: "B", successors: [])
                }
            }
        #endif
    }
}
