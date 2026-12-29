public import Array
public import Buffer_Linear
public import Buffer_Sharing
public import Memory
public import Ordinal
public import Storage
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
        public init(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Payload>.Capacity) {

            self.storage = .init(initialCapacity: capacity)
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
    public subscript(node: Graph.Node<Tag>) -> Payload? {
        guard node < count else { return nil }
        return self[unchecked: node]
    }

    @inlinable
    public subscript(unchecked node: Graph.Node<Tag>) -> Payload {
        get { storage[node.retag(Payload.self)] }
        set { storage[node.retag(Payload.self)] = newValue }
    }

    @inlinable
    public consuming func build() -> Graph.Sequential<Tag, Payload> {
        sealed()
    }

    @inlinable
    consuming func sealed() -> Graph.Sequential<Tag, Payload> {
        Graph.Sequential(storage: Tagged<Tag, Array<Payload>.Shared>(storage))
    }

    @inlinable
    public consuming func build<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
        using extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
    ) throws(Error) -> Graph.Sequential<Tag, Payload> {
        let count = count
        for index in 0..<UInt(count) {
            let source = Graph.Node<Tag>(_unchecked: Ordinal(index))
            var position: UInt = 0
            for target in extract.adjacent(self[unchecked: source]) {
                guard target < count else {
                    throw .dangling(Graph.Edge(source: source, target: target, position: Ordinal(position)))
                }
                position += 1
            }
        }
        return sealed()
    }
}

extension Graph.Sequential.Builder where Payload == Graph.Adjacency.List<Tag> {

    @inlinable
    public consuming func build() throws(Error) -> Graph.Sequential<Tag, Payload> {
        try build(using: .list)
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
    public mutating func fill(_ node: Graph.Node<Tag>, with payload: Payload) throws(Error) {
        guard node < count else { throw .absent(node) }
        self[unchecked: node] = payload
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
