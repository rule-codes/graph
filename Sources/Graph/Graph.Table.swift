#if Algorithms
    public import Cardinal
    public import Ordinal
    public import Tagged

    extension Graph {

        @usableFromInline
        struct Table<Tag: ~Copyable & ~Escapable, Value> {

            @usableFromInline
            var values: [Value]

            @inlinable
            init(_ values: [Value]) {
                self.values = values
            }
        }
    }

    extension Graph.Table where Tag: ~Copyable & ~Escapable {

        @inlinable
        init(repeating value: Value, count: Graph.Node<Tag>.Count) {
            self.init(Swift::Array(repeating: value, count: Int(clamping: UInt(count))))
        }

        @inlinable
        subscript(node: Graph.Node<Tag>) -> Value? {
            guard let index = Int(exactly: node), index < values.count else { return nil }
            return values[index]
        }

        @inlinable
        mutating func update(_ node: Graph.Node<Tag>, _ body: (inout Value) -> Void) {
            guard let index = Int(exactly: node), index < values.count else { return }
            body(&values[index])
        }
    }

    extension Graph.Table: Sendable where Tag: ~Copyable & ~Escapable, Value: Sendable {}
    extension Graph.Table: Swift.Equatable where Tag: ~Copyable & ~Escapable, Value: Swift.Equatable {}
    extension Graph.Table: Swift.Hashable where Tag: ~Copyable & ~Escapable, Value: Swift.Hashable {}
#endif
