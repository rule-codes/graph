#if Algorithms
    public import Array
    public import Bit_Vector
    internal import Buffer
    public import Buffer_Linear
    internal import Buffer_Ring
    public import Collection
    internal import Iterator
    internal import Memory
    public import Buffer_Sharing
    public import Stack
    internal import Storage
    internal import Store
    public import Tagged
    import Vector

    extension Graph.Traversal.First {

        // UNFROZEN: the traversal state follows the algorithm and will grow.
        @safe
        public struct Depth<
            Tag: ~Copyable & ~Escapable,
            Payload,
            Adjacent: Swift::Sequence<Graph.Node<Tag>>
        >: ~Copyable, Iterator.Chunk.`Protocol` {

            @usableFromInline
            let storage: Tagged<Tag, Array<Payload>.Shared>

            @usableFromInline
            let extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>

            @usableFromInline
            var stack: Stack<Graph.Node<Tag>>

            @usableFromInline
            var visited: Bit.Vector

            @usableFromInline
            let _elementBox: Graph.Traversal.First.Slot<Element>

            @usableFromInline
            init(
                storage: Tagged<Tag, Array<Payload>.Shared>,
                roots: some Swift::Sequence<Graph.Node<Tag>>,
                extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
            ) {
                self.storage = storage
                self.extract = extract
                self.stack = Stack()
                self.visited = Bit.Vector(capacity: storage.count.retag(Bit.self))
                self._elementBox = Graph.Traversal.First.Slot()

                for root in roots where root < storage.count {
                    stack.push(root)
                }
            }
        }
    }

    extension Graph.Traversal.First.Depth where Tag: ~Copyable & ~Escapable {

        public typealias Element = (node: Graph.Node<Tag>, payload: Payload)

        public typealias Failure = Never

        @_lifetime(&self)
        @inlinable
        public mutating func next(
            maximumCount: some Carrier.`Protocol`<Cardinal>
        ) -> Swift::Span<Element> {

            let box = _elementBox
            let pointer = unsafe box.pointer
            guard maximumCount.underlying > .zero else {
                let span = unsafe Span(_unsafeStart: pointer, count: 0)
                return unsafe _overrideLifetime(span, mutating: &self)
            }
            guard let value = next() else {
                let span = unsafe Span(_unsafeStart: pointer, count: 0)
                return unsafe _overrideLifetime(span, mutating: &self)
            }
            if box.isInitialized {
                unsafe pointer.pointee = value
            } else {
                unsafe pointer.initialize(to: value)
                box.isInitialized = true
            }
            let span = unsafe Span(_unsafeStart: pointer, count: 1)
            return unsafe _overrideLifetime(span, mutating: &self)
        }

        @inlinable
        public mutating func next() -> Element? {
            while let node = stack.pop() {
                let idx = node.retag(Bit.self)
                guard !visited[idx] else { continue }
                visited[idx] = true

                let payload = storage[node]

                for adjacent in extract.adjacent(payload) {
                    let adjIdx = adjacent.retag(Bit.self)
                    if !visited[adjIdx] {
                        stack.push(adjacent)
                    }
                }

                return (node, payload)
            }
            return nil
        }
    }
#endif
