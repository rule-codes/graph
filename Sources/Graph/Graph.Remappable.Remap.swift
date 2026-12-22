public import Array
extension Graph.Remappable {

    @frozen
    public struct Remap<Payload, Tag: ~Copyable & ~Escapable> {
        @usableFromInline
        let _map: (Payload, (Graph.Node<Tag>) -> Graph.Node<Tag>?) -> Payload

        @inlinable
        public init(map: @escaping (Payload, (Graph.Node<Tag>) -> Graph.Node<Tag>?) -> Payload) {
            self._map = map
        }
    }
}

extension Graph.Remappable.Remap where Tag: ~Copyable & ~Escapable {

    @inlinable
    public func map(
        _ payload: Payload,
        _ transform: (Graph.Node<Tag>) -> Graph.Node<Tag>?
    ) -> Payload {
        _map(payload, transform)
    }
}

extension Graph.Remappable.Remap where Payload == Graph.Adjacency.List<Tag> {

    @inlinable
    public static var list: Self {
        Self { payload, transform in
            Graph.Adjacency.List<Tag>(adjacent: payload.adjacent.compactMap(transform))
        }
    }
}
