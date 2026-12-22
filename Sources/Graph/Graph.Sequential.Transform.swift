#if Algorithms
    public import Array
    internal import Vector
    public import Buffer
    public import Buffer_Linear
    public import Collection
    public import Fixed
    public import Hash_Table_Indexed
    public import Hash_Table
    public import Memory
    public import Buffer_Sharing
    internal import Set
    public import Set_Ordered
    public import Storage
    public import Tagged

    extension Graph.Sequential {

        @inlinable
        public var transform: Transform { Transform(graph: self) }

        @frozen
        public struct Transform {

            public let graph: Graph.Sequential<Tag, Payload>

            @usableFromInline
            init(graph: Graph.Sequential<Tag, Payload>) {
                self.graph = graph
            }
        }
    }

    extension Graph.Sequential.Transform {

        @inlinable
        public func payloads<NewPayload>(
            _ transform: (Payload) -> NewPayload
        ) -> Graph.Sequential<Tag, NewPayload> {
            var builder = Graph.Sequential<Tag, NewPayload>.Builder(capacity: graph.count)
            for node in graph.nodes {
                _ = builder.allocate(transform(graph[node]))
            }
            return builder.build()
        }
    }

    extension Graph.Sequential.Transform {

        @inlinable
        public func subgraph(
            inducedBy nodes: consuming __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>,
            using remap: Graph.Remappable.Remap<Payload, Tag>
        ) -> Graph.Sequential<Tag, Payload>? {
            let count = graph.count

            var sortedNodes = [Graph.Node<Tag>]()
            nodes.forEach { sortedNodes.append($0) }

            sortedNodes.sort(by: <)

            for node in sortedNodes {
                guard node < count else { return nil }
            }

            var oldToNew = __Fixed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear.Bounded>(repeating: -1, count: count.retag(Int.self))
            for (newIndex, node) in sortedNodes.enumerated() {
                oldToNew[node.retag(Int.self)] = newIndex
            }

            var builder = Graph.Sequential<Tag, Payload>.Builder(capacity: count)

            for node in sortedNodes {
                let oldPayload = graph.storage[node]

                let remappedPayload = remap.map(oldPayload) { oldNode -> Graph.Node<Tag>? in
                    let newIndex = oldToNew[oldNode.retag(Int.self)]
                    return newIndex >= 0 ? Graph.Node<Tag>(_unchecked: Ordinal(UInt(newIndex))) : nil
                }

                _ = builder.allocate(remappedPayload)
            }

            return builder.build()
        }
    }

    extension Graph.Sequential.Transform where Payload == Graph.Adjacency.List<Tag> {

        @inlinable
        public func subgraph(
            inducedBy nodes: consuming __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>
        ) -> Graph.Sequential<Tag, Payload>? {
            subgraph(inducedBy: nodes, using: .list)
        }
    }

    extension Graph.Sequential.Transform: Swift.Sendable where Payload: Swift.Sendable {}
    extension Graph.Sequential.Transform: Swift.Equatable where Payload: Swift.Equatable {}
    extension Graph.Sequential.Transform: Swift.Hashable where Payload: Swift.Hashable {}
#endif
