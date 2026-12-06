public import Array
extension Graph.Remappable {

    @frozen
    public struct Remap<
        Payload,
        Tag: ~Copyable & ~Escapable,
        Adjacent: Swift::Sequence<Graph.Node<Tag>>
    > {
        @usableFromInline
        let _adjacent: (Payload) -> Adjacent

        @usableFromInline
        let _map: (Payload, (Graph.Node<Tag>) -> Graph.Node<Tag>?) -> Payload

        /// - Parameter map: Rewrites every node reference in a payload through the
        ///   transform. The transform returns `nil` for a node that no longer exists, and the
        ///   payload must drop the edge to it.
        @inlinable
        public init(
            adjacent: @escaping (Payload) -> Adjacent,
            map: @escaping (Payload, (Graph.Node<Tag>) -> Graph.Node<Tag>?) -> Payload
        ) {
            self._adjacent = adjacent
            self._map = map
        }
    }
}

extension Graph.Remappable.Remap where Tag: ~Copyable & ~Escapable {

    @inlinable
    public func adjacent(_ payload: Payload) -> Adjacent {
        _adjacent(payload)
    }

    @inlinable
    public func map(
        _ payload: Payload,
        _ transform: (Graph.Node<Tag>) -> Graph.Node<Tag>?
    ) -> Payload {
        _map(payload, transform)
    }

    @inlinable
    public var extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent> {
        Graph.Adjacency.Extract(adjacent: _adjacent)
    }
}

extension Graph.Remappable.Remap
where Payload == Graph.Adjacency.List<Tag>, Adjacent == [Graph.Node<Tag>] {

    @inlinable
    public static var list: Self {
        Self(
            adjacent: { $0.adjacent },
            map: { payload, transform in
                Graph.Adjacency.List<Tag>(adjacent: payload.adjacent.compactMap(transform))
            }
        )
    }
}
