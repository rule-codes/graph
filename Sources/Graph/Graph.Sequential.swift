public import Array
public import Buffer_Linear
public import Buffer_Sharing
public import Cardinal
internal import Collection
public import Ordinal
public import Tagged

extension Graph {

    @frozen
    public struct Sequential<Tag: ~Copyable & ~Escapable, Payload> {

        public let storage: Tagged<Tag, Array<Payload>.Shared>

        @inlinable
        init(storage: Tagged<Tag, Array<Payload>.Shared>) {
            self.storage = storage
        }
    }
}

extension Graph.Sequential where Tag: ~Copyable & ~Escapable {

    @inlinable
    public var count: Graph.Node<Tag>.Count {
        storage.underlying.count.retag(Tag.self)
    }

    @inlinable
    public var isEmpty: Bool { storage.underlying.isEmpty }

    @inlinable
    public subscript(node: Graph.Node<Tag>) -> Payload? {
        let position = node.retag(Payload.self)
        guard position < storage.underlying.count else { return nil }
        return storage.underlying[position]
    }

    @inlinable
    public subscript(unchecked node: Graph.Node<Tag>) -> Payload {
        storage.underlying[node.retag(Payload.self)]
    }

    @inlinable
    func each(_ body: (Graph.Node<Tag>, Payload) -> Void) {
        for node in nodes {
            body(node, self[unchecked: node])
        }
    }

    @inlinable
    public var nodes: some Swift::Collection<Graph.Node<Tag>> {
        (0..<UInt(count)).lazy.map { Graph.Node<Tag>(_unchecked: Ordinal($0)) }
    }
}

extension Graph.Sequential: Sendable where Tag: ~Copyable & ~Escapable, Payload: Sendable {}

extension Graph.Sequential: Swift.Equatable where Tag: ~Copyable & ~Escapable, Payload: Swift.Equatable {}
extension Graph.Sequential: Swift.Hashable where Tag: ~Copyable & ~Escapable, Payload: Swift.Hashable {}
