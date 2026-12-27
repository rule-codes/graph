#if Algorithms
    public import Bit_Vector
    public import Ordinal
    public import Tagged

    extension Graph {

        @usableFromInline
        struct Marks<Tag: ~Copyable & ~Escapable>: ~Copyable {

            @usableFromInline
            let bits: Bit.Vector

            @inlinable
            init(count: Graph.Node<Tag>.Count) {
                self.bits = Bit.Vector(capacity: count.retag(Bit.self))
            }
        }
    }

    extension Graph.Marks where Tag: ~Copyable & ~Escapable {

        @inlinable
        subscript(node: Graph.Node<Tag>) -> Bool? {
            let index = node.retag(Bit.self)
            guard index < bits.capacity else { return nil }
            return bits[index]
        }

        @inlinable
        func insert(_ node: Graph.Node<Tag>) -> Bool {
            guard self[node] == false else { return false }
            bits[node.retag(Bit.self)] = true
            return true
        }
    }
#endif
