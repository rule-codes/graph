#if Algorithms
    internal import Array
    public import Buffer_Linear
    public import Stack
    public import Storage
    public import Cardinal
    public import Tagged

    extension Graph.Traversal {

        // UNFROZEN: the traversal state follows the algorithm, which may become lazy.
        public struct Topological<
            Tag: ~Copyable & ~Escapable,
            Payload,
            Adjacent: Swift::Sequence<Graph.Node<Tag>>
        >: Swift::Sequence {

            @usableFromInline
            let elements: [(node: Graph.Node<Tag>, payload: Payload)]?

            @inlinable
            init(
                graph: Graph.Sequential<Tag, Payload>,
                roots: some Swift::Sequence<Graph.Node<Tag>>,
                extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
            ) {
                self.elements = Self.computeOrder(graph: graph, roots: roots, extract: extract)
            }
        }
    }

    extension Graph.Traversal.Topological where Tag: ~Copyable & ~Escapable {

        public typealias Element = (node: Graph.Node<Tag>, payload: Payload)

        @inlinable
        static func computeOrder(
            graph: Graph.Sequential<Tag, Payload>,
            roots: some Swift::Sequence<Graph.Node<Tag>>,
            extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
        ) -> [Element]? {
            var phases = Graph.Table<Tag, Phase>(repeating: .unvisited, count: graph.count)
            var result: [Element] = []
            result.reserve(minimum: graph.count)
            var stack = Stack<(node: Graph.Node<Tag>, entering: Bool)>()

            for root in roots where phases[root] == .unvisited {
                stack.push((root, true))

                while let (node, entering) = stack.pop() {
                    guard phases[node] != .visited, let payload = graph[node] else { continue }
                    guard entering else {
                        phases.update(node) { $0 = .visited }
                        result.append((node, payload))
                        continue
                    }

                    phases.update(node) { $0 = .visiting }
                    stack.push((node, false))
                    for adjacent in extract.adjacent(payload) {
                        switch phases[adjacent] {
                        case .unvisited: stack.push((adjacent, true))
                        case .visiting: return nil
                        case .visited, nil: break
                        }
                    }
                }
            }

            result.reverse()
            return result
        }

        @inlinable
        public var hasCycles: Bool { elements == nil }

        @inlinable
        public func makeIterator() -> IndexingIterator<[Element]> {
            (elements ?? []).makeIterator()
        }
    }

    extension Graph.Traversal.Topological: Swift.Sendable where Tag: Swift.Sendable, Payload: Swift.Sendable, Adjacent: Swift.Sendable {}
#endif
