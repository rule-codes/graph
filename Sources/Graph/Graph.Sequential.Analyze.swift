#if Algorithms
    public import Array
    public import Tagged
    public import Buffer
    public import Buffer_Linear
    public import Memory
    public import Ordinal
    public import Storage
    public import Hash_Table_Indexed
    public import Hash_Table
    public import Set_Ordered

    extension Graph.Sequential {

        @inlinable
        public func analyze<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
            using extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
        ) -> Analyze<Adjacent> {
            Analyze(graph: self, extract: extract)
        }

        @frozen
        public struct Analyze<Adjacent: Swift::Sequence<Graph.Node<Tag>>> {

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
        public var analyze: Analyze<[Graph.Node<Tag>]> {
            analyze(using: .list)
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func closure() -> Graph.Sequential<Tag, Graph.Adjacency.List<Tag>> {
            var builder = Graph.Sequential<Tag, Graph.Adjacency.List<Tag>>.Builder(capacity: .init(clamping: graph.count.retag(Graph.Adjacency.List<Tag>.self)))
            graph.each { _, payload in
                var search = Graph.Search(graph: graph, extract: extract)
                search.push(extract.adjacent(payload))

                var adjacent: [Graph.Node<Tag>] = []
                while let (node, _) = search.next() {
                    adjacent.append(node)
                }
                _ = builder.allocate(Graph.Adjacency.List(adjacent: adjacent))
            }
            return builder.sealed()
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func hasCycles(from roots: some Swift::Sequence<Graph.Node<Tag>>) -> Bool {
            graph.traverse.topological(from: roots, using: extract).hasCycles
        }

        @inlinable
        public func hasCycles(from root: Graph.Node<Tag>) -> Bool {
            hasCycles(from: Swift::CollectionOfOne(root))
        }

        @inlinable
        public func hasCycles() -> Bool {
            graph.traverse.topological(using: extract).hasCycles
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func dead(
            from roots: some Swift::Sequence<Graph.Node<Tag>>
        ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>> {
            var search = Graph.Search(graph: graph, extract: extract)
            search.push(roots)
            while search.next() != nil {}

            var result = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>()
            for node in graph.nodes where search.visited[node] == false {
                result.insert(node)
            }
            return result
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func reachable(
            from roots: some Swift::Sequence<Graph.Node<Tag>>
        ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>> {
            var result = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>(
                minimumCapacity: .init(clamping: graph.count.retag(Graph.Node<Tag>.self))
            )
            var search = Graph.Search(graph: graph, extract: extract)
            search.push(roots)
            while let (node, _) = search.next() {
                result.insert(node)
            }
            return result
        }

        @inlinable
        public func reachable(
            from root: Graph.Node<Tag>
        ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>> {
            reachable(from: Swift::CollectionOfOne(root))
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func scc(from roots: some Swift::Sequence<Graph.Node<Tag>>) -> [[Graph.Node<Tag>]] {
            var components = Graph.Components<Tag>(count: graph.count)
            var frames: [Graph.Components<Tag>.Frame<Adjacent.Iterator>] = []

            for root in roots where components.order[root] == 0 {
                if let payload = graph[root] {
                    let successors = extract.adjacent(payload).makeIterator()
                    frames.append(.init(node: root, order: components.open(root), successors: successors))
                }
                while var frame = frames.popLast() {
                    var child: Graph.Components<Tag>.Frame<Adjacent.Iterator>?
                    while child == nil, let node = frame.successors.next() {
                        guard let order = components.order[node] else { continue }
                        if order > 0 {
                            frame.low = min(frame.low, order)
                        } else if let payload = graph[node] {
                            let successors = extract.adjacent(payload).makeIterator()
                            child = .init(node: node, order: components.open(node), successors: successors)
                        }
                    }

                    if let child {
                        frames.append(frame)
                        frames.append(child)
                        continue
                    }
                    if frame.low == frame.order { components.close(frame.node) }
                    if var parent = frames.popLast() {
                        parent.low = min(parent.low, frame.low)
                        frames.append(parent)
                    }
                }
            }
            return components.closed
        }

        @inlinable
        public func scc(from root: Graph.Node<Tag>) -> [[Graph.Node<Tag>]] {
            scc(from: Swift::CollectionOfOne(root))
        }

        @inlinable
        public func scc() -> [[Graph.Node<Tag>]] {
            scc(from: graph.nodes)
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func forest<Weight: Swift::Comparable & AdditiveArithmetic>(
            weight: (Payload, Graph.Edge<Tag>) -> Weight
        ) -> Graph.Forest<Tag, Weight> {
            let count = graph.count
            var candidates: [(edge: Graph.Edge<Tag>, weight: Weight)] = []
            candidates.reserveCapacity(Int(clamping: count))
            graph.each { source, payload in
                for (position, target) in extract.adjacent(payload).enumerated() where target < count {
                    let edge = Graph.Edge(source: source, target: target, position: Ordinal(UInt(position)))
                    candidates.append((edge, weight(payload, edge)))
                }
            }
            candidates.sort { first, second in
                if first.weight != second.weight { return first.weight < second.weight }
                if first.edge.source != second.edge.source { return first.edge.source < second.edge.source }
                return first.edge.position < second.edge.position
            }

            var partition = Graph.Partition(nodes: graph.nodes)
            var edges: [Graph.Edge<Tag>] = []
            edges.reserveCapacity(Int(clamping: count))
            var total = Weight.zero
            for candidate in candidates where partition.merge(candidate.edge.source, candidate.edge.target) {
                edges.append(candidate.edge)
                total += candidate.weight
            }
            let trees = graph.nodes.count { partition.root(of: $0) == $0 }
            return Graph.Forest(edges: edges, weight: total, trees: trees)
        }
    }
#endif
