#if Algorithms
    public import Array
    public import Tagged
    public import Buffer
    public import Buffer_Linear
    public import Memory
    public import Storage
    public import Hash_Table_Indexed
    public import Hash_Table
    public import Set_Ordered

    extension Graph.Sequential {

        @inlinable
        public func reverse<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
            using extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
        ) -> Reverse<Adjacent> {
            Reverse(graph: self, extract: extract)
        }

        @frozen
        public struct Reverse<Adjacent: Swift::Sequence<Graph.Node<Tag>>> {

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

    extension Graph.Sequential where Payload == Graph.Adjacency.List<Tag> {

        @inlinable
        public var reverse: Reverse<[Graph.Node<Tag>]> {
            reverse(using: .list)
        }
    }

    extension Graph.Sequential.Reverse {

        @inlinable
        public func reversed() -> Graph.Sequential<Tag, Graph.Adjacency.List<Tag>> {
            let count = graph.count
            var sources = Graph.Table<Tag, [Graph.Node<Tag>]>(repeating: [], count: count)
            graph.each { source, payload in
                for target in extract.adjacent(payload) {
                    sources.update(target) { $0.append(source) }
                }
            }

            var builder = Graph.Sequential<Tag, Graph.Adjacency.List<Tag>>.Builder(capacity: .init(clamping: count.retag(Graph.Adjacency.List<Tag>.self)))
            for adjacent in sources.values {
                _ = builder.allocate(Graph.Adjacency.List(adjacent: adjacent))
            }
            return builder.sealed()
        }
    }

    extension Graph.Sequential.Reverse {

        @inlinable
        public func reachable(
            to target: Graph.Node<Tag>
        ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>> {
            var result = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>()

            var search = Graph.Search(graph: reversed(), extract: .list)
            search.push(Swift::CollectionOfOne(target))
            while let (node, _) = search.next() {
                result.insert(node)
            }
            return result
        }
    }
#endif
