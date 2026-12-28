#if Algorithms
    import Buffer
    import Buffer_Linear
    import Graph
    import Hash_Table
    import Hash_Table_Indexed
    import Memory
    import Ordinal
    import Random
    import Set_Ordered
    import Storage
    import Tagged
    import Testing

    @Suite
    struct `Graph.Adjacency.Extract Tests` {
        typealias Nodes = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Drawn>>>.Linear>>

        static func order(_ nodes: borrowing Nodes) -> [Graph.Node<Drawn>] {
            var order: [Graph.Node<Drawn>] = []
            nodes.forEach { order.append($0) }
            return order
        }

        static func breadth(_ graph: Graph.Sequential<Drawn, Weighing<Int>>, from root: Graph.Node<Drawn>) -> [Graph.Node<Drawn>] {
            var traversal = graph.traverse.first(using: .targets()).breadth(from: root)
            var order: [Graph.Node<Drawn>] = []
            while let (node, _) = traversal.next() { order.append(node) }
            return order
        }

        static func depth(_ graph: Graph.Sequential<Drawn, Weighing<Int>>, from root: Graph.Node<Drawn>) -> [Graph.Node<Drawn>] {
            var traversal = graph.traverse.first(using: .targets()).depth(from: root)
            var order: [Graph.Node<Drawn>] = []
            while let (node, _) = traversal.next() { order.append(node) }
            return order
        }

        static let past: [Graph.Node<Drawn>] = [node(3), node(4), Graph.Node<Drawn>(_unchecked: Ordinal(.max))]

        static var line: Graph.Sequential<Drawn, Weighing<Int>> {
            graph(count: 3, arcs: [Arc(source: 0, target: 1, weight: 1), Arc(source: 1, target: 2, weight: 1)])
        }

        @Test(arguments: 0..<60 as Range<UInt64>)
        func `A successor outside the graph is passed over`(seed: UInt64) throws {
            var generator = Random.Splitmix64(seed: seed)
            let count = Int.random(in: 1...6, using: &generator)
            let drawn = arcs(count: count, most: 12, using: &generator).map {
                Arc(source: $0.source, target: $0.target + Int.random(in: 0...2, using: &generator), weight: $0.weight)
            }
            let loose = graph(count: count, arcs: drawn)
            let strict = graph(count: count, arcs: drawn.filter { $0.target < count })
            let (some, all) = (loose.analyze(using: .targets()), strict.analyze(using: .targets()))

            #expect(some.closure() == all.closure())
            #expect(some.hasCycles() == all.hasCycles())
            #expect(some.scc() == all.scc())
            #expect(loose.reverse(using: .targets()).reversed() == strict.reverse(using: .targets()).reversed())

            let forests = (
                some.forest { $0.weights[unchecked: $1.position] }, all.forest { $0.weights[unchecked: $1.position] }
            )
            #expect(forests.0.weight == forests.1.weight)
            #expect(forests.0.trees == forests.1.trees)
            #expect(forests.0.edges.map(\.target) == forests.1.edges.map(\.target))

            for source in strict.nodes {
                #expect(Self.order(some.reachable(from: source)) == Self.order(all.reachable(from: source)))
                #expect(Self.order(some.dead(from: [source])) == Self.order(all.dead(from: [source])))
                #expect(some.scc(from: source) == all.scc(from: source))
                #expect(some.hasCycles(from: source) == all.hasCycles(from: source))
                #expect(Self.breadth(loose, from: source) == Self.breadth(strict, from: source))
                #expect(Self.depth(loose, from: source) == Self.depth(strict, from: source))
                #expect(
                    loose.traverse.topological(from: source, using: .targets()).map(\.node)
                        == strict.traverse.topological(from: source, using: .targets()).map(\.node)
                )
                #expect(
                    Self.order(loose.reverse(using: .targets()).reachable(to: source))
                        == Self.order(strict.reverse(using: .targets()).reachable(to: source))
                )
                for target in strict.nodes {
                    let (long, short) = (loose.path(using: .targets()), strict.path(using: .targets()))
                    #expect(long.exists(from: source, to: target) == short.exists(from: source, to: target))
                    #expect(long.shortest(from: source, to: target) == short.shortest(from: source, to: target))
                    let weighted = (
                        try long.weighted(from: source, to: target) { $0.weights[unchecked: $1.position] },
                        try short.weighted(from: source, to: target) { $0.weights[unchecked: $1.position] }
                    )
                    #expect(weighted.0?.path == weighted.1?.path)
                    #expect(weighted.0?.distance == weighted.1?.distance)
                }
            }
        }

        @Test(arguments: past)
        func `A root outside the graph reaches nothing`(outside: Graph.Node<Drawn>) throws {
            let line = Self.line
            let analyze = line.analyze(using: .targets())
            #expect(line[outside] == nil)
            #expect(Self.order(analyze.reachable(from: outside)).isEmpty)
            #expect(Self.order(analyze.dead(from: [outside])) == [node(0), node(1), node(2)])
            #expect(analyze.scc(from: outside).isEmpty)
            #expect(!analyze.hasCycles(from: outside))
            #expect(Self.breadth(line, from: outside).isEmpty)
            #expect(Self.depth(line, from: outside).isEmpty)
            #expect(line.traverse.topological(from: outside, using: .targets()).map(\.node).isEmpty)
            #expect(Self.order(line.reverse(using: .targets()).reachable(to: outside)).isEmpty)
        }

        @Test(arguments: past)
        func `No path leads to or from a node outside the graph`(outside: Graph.Node<Drawn>) throws {
            let leaving = graph(count: 3, arcs: [Arc(source: 0, target: 1, weight: 1), Arc(source: 1, target: 3, weight: 1)])
            let path = leaving.path(using: .targets())
            #expect(!path.exists(from: node(0), to: outside))
            #expect(!path.exists(from: outside, to: node(0)))
            #expect(!path.exists(from: outside, to: outside))
            #expect(path.shortest(from: node(0), to: outside) == nil)
            #expect(path.shortest(from: outside, to: node(0)) == nil)
            #expect(path.shortest(from: outside, to: outside) == nil)

            let from = try path.distances(from: outside) { _, _ in 1 }
            #expect(leaving.nodes.allSatisfy { from[$0] == nil })
            #expect(from[outside] == nil)
            let to = try path.distances(from: node(0)) { _, _ in 1 }
            #expect(to[outside] == nil)
            #expect(to.predecessor(of: outside) == nil)
            #expect(to.path(to: outside) == nil)
        }

        @Test(arguments: past)
        func `A subgraph takes no node outside the graph`(outside: Graph.Node<Drawn>) {
            var nodes = Nodes()
            _ = nodes.insert(outside)
            let remap = Graph.Remappable.Remap<Weighing<Int>, Drawn> { payload, _ in payload }
            #expect(Self.line.transform.subgraph(inducedBy: nodes, using: remap) == nil)
        }

        @Test
        func `A subgraph drops a successor outside the graph`() {
            var nodes = Nodes()
            _ = nodes.insert(node(1))
            _ = nodes.insert(node(2))
            let remap = Graph.Remappable.Remap<Weighing<Int>, Drawn> { payload, position in
                Weighing(targets: payload.targets.compactMap(position), weights: [])
            }
            let leaving = graph(count: 3, arcs: [Arc(source: 1, target: 3, weight: 1), Arc(source: 1, target: 2, weight: 1)])
            let subgraph = leaving.transform.subgraph(inducedBy: nodes, using: remap)
            #expect(subgraph?.count == 2)
            #expect(subgraph?[node(0)]?.targets == [node(1)])
        }

        @Test
        func `A cycle that no given root names is found`() {
            let cyclic = graph(count: 3, arcs: [Arc(source: 1, target: 2, weight: 1), Arc(source: 2, target: 1, weight: 1)])
            #expect(cyclic.analyze(using: .targets()).hasCycles())
            #expect(!cyclic.analyze(using: .targets()).hasCycles(from: node(0)))
        }
    }
#endif
