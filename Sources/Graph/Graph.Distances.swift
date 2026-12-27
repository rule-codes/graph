#if Algorithms
    public import Ordinal
    public import Tagged

    extension Graph {

        @frozen
        public struct Distances<Tag: ~Copyable & ~Escapable, Weight: Swift::Comparable & AdditiveArithmetic> {

            public let source: Graph.Node<Tag>

            @usableFromInline
            var weights: Graph.Table<Tag, Weight?>

            @usableFromInline
            var predecessors: Graph.Table<Tag, Graph.Edge<Tag>?>

            @inlinable
            init(source: Graph.Node<Tag>, count: Graph.Node<Tag>.Count) {
                self.source = source
                self.weights = Graph.Table(repeating: nil, count: count)
                self.predecessors = Graph.Table(repeating: nil, count: count)
            }
        }
    }

    extension Graph.Distances where Tag: ~Copyable & ~Escapable {

        @inlinable
        public subscript(node: Graph.Node<Tag>) -> Weight? {
            weights[node].flatMap { $0 }
        }

        @inlinable
        public func predecessor(of node: Graph.Node<Tag>) -> Graph.Edge<Tag>? {
            predecessors[node].flatMap { $0 }
        }

        @inlinable
        public func path(to target: Graph.Node<Tag>) -> [Graph.Node<Tag>]? {
            guard self[target] != nil else { return nil }
            var path = [target]
            var node = target
            while let edge = predecessor(of: node) {
                node = edge.source
                path.append(node)
            }
            path.reverse()
            return path
        }
    }

    extension Graph.Distances: Sendable where Tag: ~Copyable & ~Escapable, Weight: Sendable {}
    extension Graph.Distances: Swift.Equatable where Tag: ~Copyable & ~Escapable {}
    extension Graph.Distances: Swift.Hashable where Tag: ~Copyable & ~Escapable, Weight: Swift.Hashable {}
#endif
