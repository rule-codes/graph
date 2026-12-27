#if Algorithms
    public import Ordinal
    public import Tagged

    extension Graph {

        @usableFromInline
        struct Partition<Tag: ~Copyable & ~Escapable> {

            @usableFromInline
            var parents: [Graph.Node<Tag>]

            @inlinable
            init(nodes: some Swift::Sequence<Graph.Node<Tag>>) {
                self.parents = Swift::Array(nodes)
            }
        }
    }

    extension Graph.Partition where Tag: ~Copyable & ~Escapable {

        @inlinable
        mutating func root(of node: Graph.Node<Tag>) -> Graph.Node<Tag> {
            var node = node
            while parents[unchecked: node] != node {
                parents[Int(bitPattern: node)] = parents[unchecked: parents[unchecked: node]]
                node = parents[unchecked: node]
            }
            return node
        }

        @inlinable
        mutating func merge(_ first: Graph.Node<Tag>, _ second: Graph.Node<Tag>) -> Bool {
            let first = root(of: first)
            let second = root(of: second)
            guard first != second else { return false }
            parents[Int(bitPattern: second)] = first
            return true
        }
    }
#endif
