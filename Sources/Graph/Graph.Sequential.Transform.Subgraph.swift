#if Algorithms
    public import Array
    public import Buffer
    public import Buffer_Linear
    public import Buffer_Linear_Bounded_Primitive
    public import Buffer_Linear_Primitive
    public import Collection
    public import Fixed
    public import Hash_Indexed_Primitive
    public import Hash_Table_Primitive
    public import Memory
    public import Memory_Allocator
    internal import Memory_Allocator_Protocol
    public import Ownership_Shared_Primitive
    internal import Set
    public import Set_Ordered
    public import Set_Ordered_Primitive
    public import Storage
    public import Tagged

    extension Graph.Sequential.Transform {

        @inlinable
        public func subgraph<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
            inducedBy nodes: consuming __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>,
            using remap: Graph.Remappable.Remap<Payload, Tag, Adjacent>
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

                let remappedPayload = remap.mapNodes(oldPayload) { oldNode -> Graph.Node<Tag>? in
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
#endif
