#if Algorithms
    import Graph
    import Random
    import Testing

    @Suite
    struct `Graph.Components Tests` {
        @Test(arguments: 0..<60 as Range<UInt64>)
        func `A component holds the nodes that reach each other, and stands after those it reaches`(seed: UInt64) {
            var generator = Random.Splitmix64(seed: seed)
            let count = Int.random(in: 1...7, using: &generator)
            let drawn = graph(count: count, arcs: arcs(count: count, most: 14, using: &generator))
            let path = drawn.path(using: .targets())
            let components = drawn.analyze(using: .targets()).scc()

            #expect(components.flatMap(\.self).sorted() == Swift.Array(drawn.nodes))
            for (position, component) in components.enumerated() {
                for node in component {
                    let mutual = drawn.nodes.filter { path.exists(from: node, to: $0) && path.exists(from: $0, to: node) }
                    #expect(component.sorted() == mutual)
                    #expect(components[(position + 1)...].joined().allSatisfy { !path.exists(from: node, to: $0) })
                }
            }
        }
    }
#endif
