#if Algorithms
    public import Ordinal
    public import Tagged

    extension Graph {

        @frozen
        public struct Distances<Tag: ~Copyable & ~Escapable, Weight: Swift::Comparable & AdditiveArithmetic> {

            public let source: Graph.Node<Tag>

            @usableFromInline
            var weights: [Weight?]

            @usableFromInline
            var predecessors: [Graph.Edge<Tag>?]

            @inlinable
            init(source: Graph.Node<Tag>, count: Int) {
                self.source = source
                self.weights = Swift::Array(repeating: nil, count: count)
                self.predecessors = Swift::Array(repeating: nil, count: count)
            }
        }
    }

    extension Graph.Distances where Tag: ~Copyable & ~Escapable {

        @inlinable
        public subscript(node: Graph.Node<Tag>) -> Weight? {
            guard Int(bitPattern: node) < weights.count else { return nil }
            return weights[unchecked: node]
        }

        @inlinable
        public func predecessor(of node: Graph.Node<Tag>) -> Graph.Edge<Tag>? {
            guard Int(bitPattern: node) < predecessors.count else { return nil }
            return predecessors[unchecked: node]
        }

        @inlinable
        public func path(to target: Graph.Node<Tag>) -> [Graph.Node<Tag>]? {
            guard self[target] != nil else { return nil }
            var path = [target]
            var node = target
            while let edge = predecessors[unchecked: node] {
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
