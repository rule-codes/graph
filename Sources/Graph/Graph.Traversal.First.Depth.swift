#if Algorithms
    public import Array
    public import Tagged

    extension Graph.Traversal.First {

        // UNFROZEN: the traversal state follows the algorithm and will grow.
        @safe
        public struct Depth<
            Tag: ~Copyable & ~Escapable,
            Payload,
            Adjacent: Swift::Sequence<Graph.Node<Tag>>
        >: ~Copyable, Iterator.Chunk.`Protocol` {

            @usableFromInline
            var search: Graph.Search<Tag, Payload, Adjacent>

            @usableFromInline
            let _elementBox: Graph.Traversal.First.Slot<Element>

            @inlinable
            init(
                graph: Graph.Sequential<Tag, Payload>,
                roots: some Swift::Sequence<Graph.Node<Tag>>,
                extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
            ) {
                self.search = Graph.Search(graph: graph, extract: extract)
                self._elementBox = Graph.Traversal.First.Slot()
                self.search.push(roots)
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
            box.store(value)
            let span = unsafe Span(_unsafeStart: pointer, count: 1)
            return unsafe _overrideLifetime(span, mutating: &self)
        }

        @inlinable
        public mutating func next() -> Element? {
            search.next()
        }
    }
#endif
