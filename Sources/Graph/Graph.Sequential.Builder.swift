public import Array
internal import Buffer
public import Buffer_Linear
internal import Buffer_Ring
public import Buffer_Sharing
import Collection
import Index
internal import Memory
internal import Storage
internal import Store
public import Tagged

extension Graph.Sequential {

    @frozen
    public struct Builder: ~Copyable {
        @usableFromInline
        var storage: Array<Payload>.Shared

        @inlinable
        public init() {

            self.storage = .init()
        }

        @inlinable
        public init(capacity: Graph.Node<Tag>.Count) {

            self.storage = .init(initialCapacity: capacity.retag(Payload.self))
        }
    }
}

extension Graph.Sequential.Builder {
    @inlinable
    public var count: Graph.Node<Tag>.Count {
        storage.count.retag(Tag.self)
    }

    @inlinable
    public mutating func allocate(_ payload: Payload) -> Graph.Node<Tag> {
        let id = count.map(Ordinal.init)
        storage.append(payload)
        return id
    }

    @inlinable
    public subscript(node: Graph.Node<Tag>) -> Payload {
        get { storage[node.retag(Payload.self)] }
        set { storage[node.retag(Payload.self)] = newValue }
    }

    @inlinable
    public consuming func build() -> Graph.Sequential<Tag, Payload> {
        Graph.Sequential(storage: Tagged<Tag, Array<Payload>.Shared>(storage))
    }

    @inlinable
    public consuming func build<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
        using extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
    ) -> Graph.Sequential<Tag, Payload> {
        let count = self.count
        for index in 0..<UInt(Int(bitPattern: count)) {
            let node = Graph.Node<Tag>(_unchecked: Ordinal(index))
            for adjacent in extract.adjacent(self[node]) {
                precondition(adjacent < count, "Graph.Sequential.Builder: a successor is out of range")
            }
        }
        return build()
    }
}

extension Graph.Sequential.Builder where Payload == Graph.Adjacency.List<Tag> {

    @inlinable
    public consuming func build() -> Graph.Sequential<Tag, Payload> {
        build(using: .list)
    }
}

extension Graph.Sequential.Builder {

    @inlinable
    public mutating func placeholder(
        using default: Graph.Default.Value<Payload>
    ) -> Graph.Node<Tag> {
        allocate(`default`.value)
    }

    @inlinable
    public mutating func fill(_ node: Graph.Node<Tag>, with payload: Payload) {
        storage[node.retag(Payload.self)] = payload
    }
}

extension Graph.Sequential.Builder where Payload == Graph.Adjacency.List<Tag> {

    @inlinable
    public mutating func placeholder() -> Graph.Node<Tag> {
        placeholder(using: Graph.Default.list())
    }
}

extension Graph.Sequential.Builder: Swift.Sendable where Payload: Swift.Sendable {}
extension Graph.Sequential.Builder: Swift.Equatable where Payload: Swift.Equatable {}
extension Graph.Sequential.Builder: Swift.Hashable where Payload: Swift.Hashable {}
