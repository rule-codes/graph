#if Algorithms
    import Graph
    import Ordinal
    import Random
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Graph.Forest Tests` {
        static func trees<Weight>(count: Int, arcs: [Arc<Weight>]) -> Int {
            var labels = Swift.Array(0..<count)
            for arc in arcs {
                let (kept, replaced) = (labels[arc.source], labels[arc.target])
                labels = labels.map { $0 == replaced ? kept : $0 }
            }
            return Set(labels).count
        }

        static func least<Weight: Comparable & AdditiveArithmetic & Sendable>(count: Int, arcs: [Arc<Weight>]) -> Weight? {
            let trees = trees(count: count, arcs: arcs)
            return (0..<(1 << arcs.count))
                .filter { $0.nonzeroBitCount == count - trees }
                .map { chosen in arcs.indices.filter { chosen >> $0 & 1 == 1 }.map { arcs[$0] } }
                .filter { Self.trees(count: count, arcs: $0) == trees }
                .map { $0.reduce(.zero) { $0 + $1.weight } }
                .min()
        }

        static func agree<Weight: Comparable & AdditiveArithmetic & Sendable>(count: Int, arcs: [Arc<Weight>]) {
            let drawn = graph(count: count, arcs: arcs)
            let forest = drawn.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
            let chosen = forest.edges.map { edge in
                Arc(
                    source: Int(bitPattern: edge.source),
                    target: Int(bitPattern: edge.target),
                    weight: drawn[unchecked: edge.source].weights[unchecked: edge.position]
                )
            }
            #expect(forest.weight == least(count: count, arcs: arcs))
            #expect(forest.weight == chosen.reduce(.zero) { $0 + $1.weight })
            #expect(forest.trees == trees(count: count, arcs: arcs))
            #expect(forest.trees == trees(count: count, arcs: chosen))
            #expect(forest.edges.count == count - forest.trees)
            #expect(forest.isTree == (forest.trees == 1))
        }

        @Test(arguments: 0..<60 as Range<UInt64>)
        func `A forest weighs the least of every spanning choice of edges`(seed: UInt64) {
            var generator = Random.Splitmix64(seed: seed)
            let count = Int.random(in: 1...6, using: &generator)
            let drawn = arcs(count: count, most: 9, using: &generator)
            Self.agree(count: count, arcs: drawn)
            Self.agree(
                count: count,
                arcs: drawn.map { Arc(source: $0.source, target: $0.target, weight: Double($0.weight - 3) / 4) }
            )
        }

        @Test
        func `The lighter of two parallel edges is taken`() {
            let parallel = graph(
                count: 2,
                arcs: [Arc(source: 0, target: 1, weight: 5), Arc(source: 0, target: 1, weight: 2)]
            )
            let forest = parallel.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
            #expect(forest.edges == [Graph.Edge(source: node(0), target: node(1), position: 1)])
            #expect(forest.weight == 2)
            #expect(forest.isTree)
        }

        @Test
        func `Equal weights are taken in the order of the graph`() {
            let triangle = graph(
                count: 3,
                arcs: [(0, 1), (1, 2), (2, 0)].map { Arc(source: $0.0, target: $0.1, weight: 1) }
            )
            let forest = triangle.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
            #expect(forest.edges.map(\.source) == [node(0), node(1)])
        }

        @Test
        func `A graph that is not connected has a tree for each part`() {
            let apart = graph(
                count: 5,
                arcs: [Arc(source: 0, target: 1, weight: 1), Arc(source: 3, target: 2, weight: 4)]
            )
            let forest = apart.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
            #expect(forest.trees == 3)
            #expect(forest.weight == 5)
            #expect(!forest.isTree)
        }

        @Test
        func `One node is a tree without edges and no node is no tree`() {
            let single = graph(count: 1, arcs: [Arc(source: 0, target: 0, weight: 3)])
            let forest = single.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
            #expect(forest.isTree)
            #expect(forest.edges.isEmpty)
            #expect(forest.weight == 0)

            let empty = graph(count: 0, arcs: [] as [Arc<Int>])
            #expect(!empty.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }.isTree)
        }

        @Test
        func `Equal weights are taken by source before position`() {
            let drawn = graph(
                count: 3,
                arcs: [
                    Arc(source: 0, target: 1, weight: 5), Arc(source: 0, target: 2, weight: 1),
                    Arc(source: 1, target: 2, weight: 1),
                ]
            )
            let forest = drawn.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
            #expect(
                forest.edges == [
                    Graph.Edge(source: node(0), target: node(2), position: 1),
                    Graph.Edge(source: node(1), target: node(2), position: 0),
                ]
            )
        }

        @Test
        func `A total at the largest weight is held`() {
            let drawn = graph(count: 3, arcs: [Arc(source: 0, target: 1, weight: Int8(100)), Arc(source: 1, target: 2, weight: 27)])
            #expect(drawn.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }.weight == 127)
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `A total past the largest weight stops`() async {
                await #expect(processExitsWith: .failure) {
                    let drawn = graph(count: 3, arcs: [Arc(source: 0, target: 1, weight: Int8(100)), Arc(source: 1, target: 2, weight: 28)])
                    _ = drawn.analyze(using: .targets()).forest { $0.weights[unchecked: $1.position] }
                }
            }
        #endif
    }
#endif
