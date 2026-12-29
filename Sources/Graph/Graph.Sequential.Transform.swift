#if Algorithms
    public import Array
    public import Buffer
    public import Buffer_Linear
    public import Hash_Table_Indexed
    public import Hash_Table
    public import Memory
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
            var builder = Graph.Sequential<Tag, NewPayload>.Builder(capacity: .init(clamping: graph.count.retag(NewPayload.self)))
            for node in graph.nodes {
                _ = builder.allocate(transform(graph[unchecked: node]))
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

            guard sortedNodes.allSatisfy({ $0 < count }) else { return nil }

            var positions = Graph.Table<Tag, Graph.Node<Tag>?>(repeating: nil, count: count)
            for (newIndex, node) in sortedNodes.enumerated() {
                positions.update(node) { $0 = Graph.Node<Tag>(_unchecked: Ordinal(UInt(newIndex))) }
            }

            var builder = Graph.Sequential<Tag, Payload>.Builder(capacity: .init(clamping: count.retag(Payload.self)))

            for node in sortedNodes {
                if let payload = graph[node] {
                    _ = builder.allocate(remap.map(payload) { positions[$0].flatMap { $0 } })
                }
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
