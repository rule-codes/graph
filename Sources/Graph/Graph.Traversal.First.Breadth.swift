#if Algorithms
    public import Array
    public import Buffer
    public import Buffer_Ring
    public import Memory
    public import Queue
    public import Storage
    public import Tagged

    extension Graph.Traversal.First {

        // UNFROZEN: the traversal state follows the algorithm and will grow.
        @safe
        public struct Breadth<
            Tag: ~Copyable & ~Escapable,
            Payload,
            Adjacent: Swift::Sequence<Graph.Node<Tag>>
        >: ~Copyable, Iterator.Chunk.`Protocol` {

            @usableFromInline
            let graph: Graph.Sequential<Tag, Payload>

            @usableFromInline
            let extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>

            @usableFromInline
            var queue: __Queue<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Ring>

            @usableFromInline
            let visited: Graph.Marks<Tag>

            @usableFromInline
            let _elementBox: Graph.Traversal.First.Slot<Element>

            @inlinable
            init(
                graph: Graph.Sequential<Tag, Payload>,
                roots: some Swift::Sequence<Graph.Node<Tag>>,
                extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
            ) {
                self.graph = graph
                self.extract = extract
                self.queue = Queue()
                self.visited = Graph.Marks(count: graph.count)
                self._elementBox = Graph.Traversal.First.Slot()

                for root in roots where visited.insert(root) {
                    queue.enqueue(root)
                }
            }
        }
    }

    extension Graph.Traversal.First.Breadth where Tag: ~Copyable & ~Escapable {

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
            box.store(value)
            let span = unsafe Span(_unsafeStart: pointer, count: 1)
            return unsafe _overrideLifetime(span, mutating: &self)
        }

        @inlinable
        public mutating func next() -> Element? {
            guard let node = queue.dequeue(), let payload = graph[node] else { return nil }

            for adjacent in extract.adjacent(payload) where visited.insert(adjacent) {
                queue.enqueue(adjacent)
            }

            return (node, payload)
        }
    }
#endif
