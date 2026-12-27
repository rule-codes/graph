#if Algorithms
    public import Ordinal
    public import Tagged

    extension Graph {

        @usableFromInline
        struct Partition<Tag: ~Copyable & ~Escapable> {

            @usableFromInline
            var parents: Graph.Table<Tag, Graph.Node<Tag>>

            @inlinable
            init(nodes: some Swift::Sequence<Graph.Node<Tag>>) {
                self.parents = Graph.Table(Swift::Array(nodes))
            }
        }
    }

    extension Graph.Partition where Tag: ~Copyable & ~Escapable {

        @inlinable
        mutating func root(of node: Graph.Node<Tag>) -> Graph.Node<Tag> {
            var node = node
            while let parent = parents[node], parent != node, let next = parents[parent] {
                parents.update(node) { $0 = next }
                node = next
            }
            return node
        }

        @inlinable
        mutating func merge(_ first: Graph.Node<Tag>, _ second: Graph.Node<Tag>) -> Bool {
            let first = root(of: first)
            let second = root(of: second)
            guard first != second else { return false }
            parents.update(second) { $0 = first }
            return true
        }
    }
#endif
