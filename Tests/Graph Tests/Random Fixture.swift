#if Algorithms
    import Graph
    import Ordinal
    import Tagged

    enum Drawn {}

    struct Weighing<Weight: Equatable & Sendable>: Equatable, Sendable {
        let targets: [Graph.Node<Drawn>]
        let weights: [Weight]
    }

    extension Graph.Adjacency.Extract
    where Tag == Drawn, Adjacent == [Graph.Node<Drawn>] {
        static func targets<Weight>() -> Self where Payload == Weighing<Weight> {
            Self { $0.targets }
        }
    }

    struct Arc<Weight: Equatable & Sendable> {
        let source: Int
        let target: Int
        let weight: Weight
    }

    struct Seeded: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var mixed = state
            mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
            mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
            return mixed ^ (mixed >> 31)
        }
    }

    func node(_ position: Int) -> Graph.Node<Drawn> {
        Graph.Node<Drawn>(_unchecked: Ordinal(UInt(position)))
    }

    func graph<Weight>(count: Int, arcs: [Arc<Weight>]) -> Graph.Sequential<Drawn, Weighing<Weight>> {
        var builder = Graph.Sequential<Drawn, Weighing<Weight>>.Builder()
        for source in 0..<count {
            let own = arcs.filter { $0.source == source }
            _ = builder.allocate(Weighing(targets: own.map { node($0.target) }, weights: own.map(\.weight)))
        }
        return builder.build()
    }

    func arcs(count: Int, most: Int, using generator: inout Seeded) -> [Arc<Int>] {
        (0..<Int.random(in: 0...most, using: &generator)).map { _ in
            Arc(
                source: Int.random(in: 0..<count, using: &generator),
                target: Int.random(in: 0..<count, using: &generator),
                weight: Int.random(in: 0...6, using: &generator)
            )
        }
    }
#endif
