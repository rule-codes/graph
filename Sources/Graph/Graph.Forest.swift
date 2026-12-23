#if Algorithms
    extension Graph {

        @frozen
        public struct Forest<Tag: ~Copyable & ~Escapable, Weight: Swift::Comparable & AdditiveArithmetic> {

            public let edges: [Graph.Edge<Tag>]

            public let weight: Weight

            public let trees: Int

            @inlinable
            init(edges: [Graph.Edge<Tag>], weight: Weight, trees: Int) {
                self.edges = edges
                self.weight = weight
                self.trees = trees
            }
        }
    }

    extension Graph.Forest where Tag: ~Copyable & ~Escapable {

        @inlinable
        public var isTree: Bool { trees == 1 }
    }

    extension Graph.Forest: Sendable where Tag: ~Copyable & ~Escapable, Weight: Sendable {}
    extension Graph.Forest: Swift.Equatable where Tag: ~Copyable & ~Escapable {}
    extension Graph.Forest: Swift.Hashable where Tag: ~Copyable & ~Escapable, Weight: Swift.Hashable {}
#endif
