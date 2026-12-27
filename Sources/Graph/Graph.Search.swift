#if Algorithms
    public import Array
    public import Buffer_Linear
    public import Stack
    public import Tagged

    extension Graph {

        @usableFromInline
        struct Search<
            Tag: ~Copyable & ~Escapable,
            Payload,
            Adjacent: Swift::Sequence<Graph.Node<Tag>>
        >: ~Copyable {

            @usableFromInline
            let graph: Graph.Sequential<Tag, Payload>

            @usableFromInline
            let extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>

            @usableFromInline
            let visited: Graph.Marks<Tag>

            @usableFromInline
            var stack: Stack<Graph.Node<Tag>>

            @inlinable
            init(
                graph: Graph.Sequential<Tag, Payload>,
                extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
            ) {
                self.graph = graph
                self.extract = extract
                self.visited = Graph.Marks(count: graph.count)
                self.stack = Stack()
            }
        }
    }

    extension Graph.Search where Tag: ~Copyable & ~Escapable {

        @inlinable
        @inline(__always)
        mutating func push(_ nodes: some Swift::Sequence<Graph.Node<Tag>>) {
            for node in nodes where visited[node] == false {
                stack.push(node)
            }
        }

        @inlinable
        @inline(__always)
        mutating func next() -> (node: Graph.Node<Tag>, payload: Payload)? {
            while let node = stack.pop() {
                if visited.insert(node), let payload = graph[node] {
                    push(extract.adjacent(payload))
                    return (node, payload)
                }
            }
            return nil
        }
    }
#endif
