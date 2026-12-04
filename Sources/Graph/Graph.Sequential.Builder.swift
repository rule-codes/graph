public import Array
public import Array_Primitive
internal import Buffer
public import Buffer_Linear
internal import Buffer_Ring
public import Buffer_Shared
import Collection
import Index
internal import Memory
internal import Memory_Allocator
internal import Memory_Allocator_Pool
internal import Memory_Allocator_Protocol
internal import Memory_Pool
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

            self.storage = Array<Payload>.Shared()
        }

        @inlinable
        public init(capacity: Graph.Node<Tag>.Count) {

            self.storage = Array<Payload>.Shared(initialCapacity: capacity.retag(Payload.self))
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

    /// Builds the graph, trapping if any payload names a successor at or beyond `count`.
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

    /// Builds the graph, trapping if any adjacency list names a successor at or beyond `count`.
    @inlinable
    public consuming func build() -> Graph.Sequential<Tag, Payload> {
        build(using: .list)
    }
}

extension Graph.Sequential.Builder {

    /// Allocates a placeholder node with the default payload, so that a payload can name the node before its
    /// own payload is known. Replace the placeholder with ``fill(_:with:)`` or the subscript before `build()`.
    @inlinable
    public mutating func placeholder(
        using default: Graph.Default.Value<Payload>
    ) -> Graph.Node<Tag> {
        allocate(`default`.value)
    }

    @available(*, deprecated, renamed: "placeholder(using:)")
    @inlinable
    public mutating func allocateHole(
        using default: Graph.Default.Value<Payload>
    ) -> Graph.Node<Tag> {
        placeholder(using: `default`)
    }

    @inlinable
    public mutating func fill(_ node: Graph.Node<Tag>, with payload: Payload) {
        storage[node.retag(Payload.self)] = payload
    }
}

extension Graph.Sequential.Builder where Payload == Graph.Adjacency.List<Tag> {

    /// Allocates a placeholder node with an empty adjacency list.
    @inlinable
    public mutating func placeholder() -> Graph.Node<Tag> {
        placeholder(using: Graph.Default.list())
    }

    @available(*, deprecated, renamed: "placeholder()")
    @inlinable
    public mutating func allocateHole() -> Graph.Node<Tag> {
        placeholder()
    }
}
