#if Algorithms
    extension Graph.Distances where Tag: ~Copyable & ~Escapable {

        @usableFromInline
        struct Entry: Swift::Comparable {
            @usableFromInline let node: Graph.Node<Tag>
            @usableFromInline let distance: Weight

            @inlinable
            init(node: Graph.Node<Tag>, distance: Weight) {
                self.node = node
                self.distance = distance
            }
        }
    }

    extension Graph.Distances.Entry where Tag: ~Copyable & ~Escapable {
        @inlinable
        static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.distance < rhs.distance
        }
    }
#endif
