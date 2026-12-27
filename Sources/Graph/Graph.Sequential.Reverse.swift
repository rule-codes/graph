#if Algorithms
    public import Array
    public import Tagged
    public import Buffer
    public import Buffer_Linear
    public import Collection
    public import Fixed
    public import Memory
    public import Buffer_Sharing
    public import Storage
    import Vector
    public import Bit_Vector
    public import Hash_Table_Indexed
    public import Hash_Table
    internal import Set
    public import Set_Ordered
    public import Stack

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
            guard count > .zero else {
                let builder = Graph.Sequential<Tag, Graph.Adjacency.List<Tag>>.Builder()
                return builder.build()
            }

            var reversedAdjacent = graph.column(repeating: [Graph.Node<Tag>]())

            for source in graph.nodes {
                let payload = graph.storage[source]

                for target in extract.adjacent(payload) {

                    guard reversedAdjacent.modify(at: target.retag([Graph.Node<Tag>].self), { $0.append(source) }) != nil else {
                        preconditionFailure("Graph.Sequential.Reverse: a successor is out of range")
                    }
                }
            }

            var builder = Graph.Sequential<Tag, Graph.Adjacency.List<Tag>>.Builder(capacity: count)
            for source in graph.nodes {
                _ = builder.allocate(
                    Graph.Adjacency.List(
                        adjacent: reversedAdjacent[source.retag([Graph.Node<Tag>].self)]
                    )
                )
            }

            return builder.build()
        }
    }

    extension Graph.Sequential.Reverse {

        @inlinable
        public func reachable(
            to target: Graph.Node<Tag>
        ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>> {
            let count = graph.count
            var result = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>()

            guard count > .zero else { return result }

            guard target < count else { return result }

            let reversedGraph = self.reversed()

            let visited = Bit.Vector(capacity: count.retag(Bit.self))
            var stack = Stack<Graph.Node<Tag>>()

            stack.push(target)

            while let node = stack.pop() {
                let idx = node.retag(Bit.self)
                guard !visited[idx] else { continue }
                visited[idx] = true
                result.insert(node)

                let payload = reversedGraph.storage[node]
                for adjacent in payload.adjacent {
                    let adjIdx = adjacent.retag(Bit.self)
                    if !visited[adjIdx] {
                        stack.push(adjacent)
                    }
                }
            }

            return result
        }
    }
#endif
