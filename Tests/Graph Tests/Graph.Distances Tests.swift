#if Algorithms
    import Graph
    import Ordinal
    import Random
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Graph.Distances Tests` {
        static func simple<Weight: Comparable & AdditiveArithmetic & Sendable>(
            from source: Int,
            to target: Int,
            arcs: [Arc<Weight>],
            passed: Set<Int> = []
        ) -> Weight? {
            if source == target { return .zero }
            return arcs.filter { $0.source == source && !passed.contains($0.target) }
                .compactMap { arc in
                    simple(from: arc.target, to: target, arcs: arcs, passed: passed.union([source]))
                        .map { arc.weight + $0 }
                }
                .min()
        }

        static func agree<Weight: Comparable & AdditiveArithmetic & Sendable>(count: Int, arcs: [Arc<Weight>]) throws {
            let path = graph(count: count, arcs: arcs).path(using: .targets())
            for source in 0..<count {
                let distances = try path.distances(from: node(source)) { $0.weights[unchecked: $1.position] }
                for target in 0..<count {
                    let expected = simple(from: source, to: target, arcs: arcs)
                    #expect(distances[node(target)] == expected)
                    #expect((distances.path(to: node(target)) == nil) == (expected == nil))

                    var total = Weight.zero
                    var current = node(target)
                    while let edge = distances.predecessor(of: current) {
                        total += path.graph[unchecked: edge.source].weights[unchecked: edge.position]
                        #expect(path.graph[unchecked: edge.source].targets[unchecked: edge.position] == current)
                        current = edge.source
                    }
                    if let expected {
                        #expect(total == expected)
                        #expect(current == node(source))
                    }

                    let weighted = try path.weighted(from: node(source), to: node(target)) { $0.weights[unchecked: $1.position] }
                    #expect(weighted?.distance == expected)
                    #expect(weighted?.path == distances.path(to: node(target)))
                }
            }
        }

        @Test(arguments: 0..<60 as Range<UInt64>)
        func `Distances equal the least of every simple path`(seed: UInt64) throws {
            var generator = Random.Splitmix64(seed: seed)
            let count = Int.random(in: 1...6, using: &generator)
            let drawn = arcs(count: count, most: 12, using: &generator)
            try Self.agree(count: count, arcs: drawn)
            try Self.agree(
                count: count,
                arcs: drawn.map { Arc(source: $0.source, target: $0.target, weight: Double($0.weight) / 4) }
            )
        }

        @Test
        func `The lighter of two parallel edges is the predecessor`() throws {
            let parallel = graph(
                count: 2,
                arcs: [Arc(source: 0, target: 1, weight: 5), Arc(source: 0, target: 1, weight: 2)]
            )
            let distances = try parallel.path(using: .targets()).distances(from: node(0)) { $0.weights[unchecked: $1.position] }
            #expect(distances[node(1)] == 2)
            #expect(distances.predecessor(of: node(1)) == Graph.Edge(source: node(0), target: node(1), position: 1))
        }

        @Test
        func `Of equal paths the first found stays`() throws {
            let diamond = graph(
                count: 4,
                arcs: [(0, 1), (0, 2), (1, 3), (2, 3)].map { Arc(source: $0.0, target: $0.1, weight: 1) }
            )
            let distances = try diamond.path(using: .targets()).distances(from: node(0)) { $0.weights[unchecked: $1.position] }
            #expect(distances[node(3)] == 2)
            #expect(distances.path(to: node(3))?.count == 3)
        }

        @Test
        func `A node without a path has no distance`() throws {
            let apart = graph(count: 3, arcs: [Arc(source: 1, target: 0, weight: 1)])
            let distances = try apart.path(using: .targets()).distances(from: node(0)) { $0.weights[unchecked: $1.position] }
            #expect(distances[node(1)] == nil)
            #expect(distances.predecessor(of: node(2)) == nil)
            #expect(distances.path(to: node(1)) == nil)
        }

        @Test
        func `A graph of one node has the zero distance alone`() throws {
            let single = graph(count: 1, arcs: [Arc(source: 0, target: 0, weight: 3)])
            let distances = try single.path(using: .targets()).distances(from: node(0)) { $0.weights[unchecked: $1.position] }
            #expect(distances.source == node(0))
            #expect(distances[node(0)] == 0)
            #expect(distances.predecessor(of: node(0)) == nil)
            #expect(distances.path(to: node(0)) == [node(0)])
        }

        @Test
        func `A node outside the graph has no distance and reaches none`() throws {
            let path = graph(count: 1, arcs: [] as [Arc<Int>]).path(using: .targets())
            let inside = try path.distances(from: node(0)) { $0.weights[unchecked: $1.position] }
            #expect(inside[node(9)] == nil)
            #expect(inside.predecessor(of: node(9)) == nil)
            let outside = try path.distances(from: node(9)) { $0.weights[unchecked: $1.position] }
            #expect(outside[node(0)] == nil)
            #expect(outside[node(9)] == nil)
        }

        @Test
        func `A negative weight is refused and names its edge`() {
            let path = graph(
                count: 3,
                arcs: [Arc(source: 0, target: 1, weight: 1), Arc(source: 1, target: 2, weight: -1)]
            ).path(using: .targets())
            let refused = Graph.Edge<Drawn>.Error.negative(Graph.Edge(source: node(1), target: node(2), position: 0))
            #expect(throws: refused) { try path.distances(from: node(0)) { $0.weights[unchecked: $1.position] } }
            #expect(throws: refused) {
                try path.weighted(from: node(0), to: node(1)) { $0.weights[unchecked: $1.position] }
            }
        }

        @Test
        func `Each edge is weighed once, nearest node first`() throws {
            let drawn = graph(
                count: 4,
                arcs: [
                    Arc(source: 0, target: 1, weight: 10), Arc(source: 0, target: 2, weight: 1),
                    Arc(source: 2, target: 1, weight: 1), Arc(source: 1, target: 3, weight: 1),
                ]
            )
            var weighed: [Graph.Node<Drawn>] = []
            let distances = try drawn.path(using: .targets()).distances(from: node(0)) { payload, edge in
                weighed.append(edge.source)
                return payload.weights[unchecked: edge.position]
            }
            #expect(weighed == [node(0), node(0), node(2), node(1)])
            #expect(distances[node(3)] == 3)
        }

        @Test
        func `A distance at the largest weight is held`() throws {
            let drawn = graph(count: 3, arcs: [Arc(source: 0, target: 1, weight: Int8(100)), Arc(source: 1, target: 2, weight: 27)])
            let distances = try drawn.path(using: .targets()).distances(from: node(0)) { $0.weights[unchecked: $1.position] }
            #expect(distances[node(2)] == 127)
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `A distance past the largest weight stops`() async {
                await #expect(processExitsWith: .failure) {
                    let drawn = graph(count: 3, arcs: [Arc(source: 0, target: 1, weight: Int8(100)), Arc(source: 1, target: 2, weight: 28)])
                    _ = try drawn.path(using: .targets()).distances(from: node(0)) { $0.weights[unchecked: $1.position] }
                }
            }
        #endif
    }
#endif
