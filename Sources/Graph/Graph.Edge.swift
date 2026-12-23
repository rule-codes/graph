public import Ordinal

extension Graph {

    @frozen
    public struct Edge<Tag: ~Copyable & ~Escapable> {

        public let source: Graph.Node<Tag>

        public let target: Graph.Node<Tag>

        public let position: Ordinal

        @inlinable
        public init(source: Graph.Node<Tag>, target: Graph.Node<Tag>, position: Ordinal) {
            self.source = source
            self.target = target
            self.position = position
        }
    }
}

extension Graph.Edge: Sendable where Tag: ~Copyable & ~Escapable {}
extension Graph.Edge: Swift.Equatable where Tag: ~Copyable & ~Escapable {}
extension Graph.Edge: Swift.Hashable where Tag: ~Copyable & ~Escapable {}
