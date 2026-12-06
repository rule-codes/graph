#if Algorithms
    public import Array
    public import Tagged
    internal import Buffer_Linear
    import Buffer_Sharing

    extension Graph.Sequential.Traverse {

        @inlinable
        public func first<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
            using extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
        ) -> First<Adjacent> {
            First(graph: graph, extract: extract)
        }

        @frozen
        public struct First<Adjacent: Swift::Sequence<Graph.Node<Tag>>> {

            public let graph: Graph.Sequential<Tag, Payload>

            public let extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>

            @usableFromInline
            init(
                graph: Graph.Sequential<Tag, Payload>,
                extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
            ) {
                self.graph = graph
                self.extract = extract
            }
        }
    }

    extension Graph.Sequential.Traverse where Payload == Graph.Adjacency.List<Tag> {

        @inlinable
        public var first: First<[Graph.Node<Tag>]> {
            first(using: .list)
        }
    }

    extension Graph.Sequential.Traverse.First {

        @inlinable
        public func breadth(
            from roots: some Swift::Sequence<Graph.Node<Tag>>
        ) -> Graph.Traversal.First.Breadth<Tag, Payload, Adjacent> {
            Graph.Traversal.First.Breadth(storage: graph.storage, roots: roots, extract: extract)
        }

        @inlinable
        public func breadth(
            from root: Graph.Node<Tag>
        ) -> Graph.Traversal.First.Breadth<Tag, Payload, Adjacent> {
            breadth(from: Swift::CollectionOfOne(root))
        }
    }

    extension Graph.Sequential.Traverse.First {

        @inlinable
        public func depth(
            from roots: some Swift::Sequence<Graph.Node<Tag>>
        ) -> Graph.Traversal.First.Depth<Tag, Payload, Adjacent> {
            Graph.Traversal.First.Depth(storage: graph.storage, roots: roots, extract: extract)
        }

        @inlinable
        public func depth(
            from root: Graph.Node<Tag>
        ) -> Graph.Traversal.First.Depth<Tag, Payload, Adjacent> {
            depth(from: Swift::CollectionOfOne(root))
        }
    }
#endif
