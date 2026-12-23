#if Algorithms
    public import Array
    public import Tagged
    public import Bit_Vector
    public import Buffer
    public import Buffer_Linear
    public import Collection
    public import Fixed
    public import Memory
    public import Ordinal
    public import Buffer_Sharing
    public import Stack
    public import Storage
    import Vector
    public import Hash_Table_Indexed
    public import Hash_Table
    internal import Set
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
            let count = graph.count
            guard count > .zero else {
                let builder = Graph.Sequential<Tag, Graph.Adjacency.List<Tag>>.Builder()
                return builder.build()
            }

            var closureAdjacent = __Fixed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<[Graph.Node<Tag>]>>.Linear.Bounded>(
                repeating: [],
                count: count.retag([Graph.Node<Tag>].self)
            )

            for source in graph.nodes {
                let visited = Bit.Vector(capacity: count.retag(Bit.self))
                var stack = Stack<Graph.Node<Tag>>()

                let sourcePayload = graph.storage[source]
                for adjacent in extract.adjacent(sourcePayload) {
                    stack.push(adjacent)
                }

                while let node = stack.pop() {
                    let idx = node.retag(Bit.self)
                    guard !visited[idx] else { continue }
                    visited[idx] = true

                    closureAdjacent[source.retag([Graph.Node<Tag>].self)].append(node)

                    let payload = graph.storage[node]
                    for adjacent in extract.adjacent(payload) {
                        let adjIdx = adjacent.retag(Bit.self)
                        if !visited[adjIdx] {
                            stack.push(adjacent)
                        }
                    }
                }
            }

            var builder = Graph.Sequential<Tag, Graph.Adjacency.List<Tag>>.Builder(capacity: count)
            for source in graph.nodes {
                _ = builder.allocate(
                    Graph.Adjacency.List(
                        adjacent: closureAdjacent[source.retag([Graph.Node<Tag>].self)]
                    )
                )
            }

            return builder.build()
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
            let count = graph.count
            var result = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>()

            guard count > .zero else { return result }

            let visited = Bit.Vector(capacity: count.retag(Bit.self))
            var stack = Stack<Graph.Node<Tag>>()

            for root in roots {
                let idx = root.retag(Bit.self)
                if root < count && !visited[idx] {
                    stack.push(root)
                }
            }

            while let node = stack.pop() {
                let idx = node.retag(Bit.self)
                guard !visited[idx] else { continue }
                visited[idx] = true

                let payload = graph.storage[node]
                for adjacent in extract.adjacent(payload) {
                    let adjIdx = adjacent.retag(Bit.self)
                    if !visited[adjIdx] {
                        stack.push(adjacent)
                    }
                }
            }

            for node in graph.nodes {
                let idx = node.retag(Bit.self)
                if !visited[idx] {
                    result.insert(node)
                }
            }

            return result
        }
    }

    extension Graph.Sequential.Analyze {

        @inlinable
        public func reachable(
            from roots: some Swift::Sequence<Graph.Node<Tag>>
        ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>> {
            let count = graph.count

            var result = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Linear>>(
                minimumCapacity: count.retag(Graph.Node<Tag>.self)
            )
            guard count > .zero else { return result }

            let visited = Bit.Vector(capacity: count.retag(Bit.self))
            var stack = Stack<Graph.Node<Tag>>()

            for root in roots {
                let idx = root.retag(Bit.self)
                if root < count && !visited[idx] {
                    stack.push(root)
                }
            }

            while let node = stack.pop() {
                let idx = node.retag(Bit.self)
                guard !visited[idx] else { continue }
                visited[idx] = true
                result.insert(node)

                let payload = graph.storage[node]
                for adjacent in extract.adjacent(payload) {
                    let adjIdx = adjacent.retag(Bit.self)
                    if !visited[adjIdx] {
                        stack.push(adjacent)
                    }
                }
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
            let count = graph.count
            guard count > .zero else { return [] }

            var nodeIndex = __Fixed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear.Bounded>(repeating: -1, count: count.retag(Int.self))
            var lowLink = __Fixed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear.Bounded>(repeating: 0, count: count.retag(Int.self))
            let onStack = Bit.Vector(capacity: count.retag(Bit.self))

            var index = 0
            var sccStack = Stack<Graph.Node<Tag>>()
            var components = [[Graph.Node<Tag>]]()

            var callStack: [(node: Graph.Node<Tag>, adjacents: [Graph.Node<Tag>], adjIndex: Int, phase: Bool)] = []

            for root in roots {
                guard root < count else { continue }
                if nodeIndex[root.retag(Int.self)] != -1 { continue }

                let rootPayload = graph.storage[root]
                let rootAdjacents = Swift::Array(extract.adjacent(rootPayload))
                callStack.append((root, rootAdjacents, 0, true))

                while !callStack.isEmpty {
                    let frameIndex = callStack.endIndex - 1
                    var frame = callStack[frameIndex]
                    let node = frame.node

                    if frame.phase {

                        nodeIndex[node.retag(Int.self)] = index
                        lowLink[node.retag(Int.self)] = index
                        index += 1
                        sccStack.push(frame.node)
                        onStack[frame.node.retag(Bit.self)] = true

                        callStack[frameIndex].phase = false
                        frame.phase = false
                    }

                    var pushedChild = false
                    while frame.adjIndex < frame.adjacents.count {
                        let adjacent = frame.adjacents[frame.adjIndex]
                        callStack[frameIndex].adjIndex += 1
                        frame.adjIndex += 1

                        if nodeIndex[adjacent.retag(Int.self)] == -1 {

                            let adjPayload = graph.storage[adjacent]
                            let adjAdjacents = Swift::Array(extract.adjacent(adjPayload))
                            callStack.append((adjacent, adjAdjacents, 0, true))
                            pushedChild = true
                            break
                        } else if onStack[adjacent.retag(Bit.self)] {

                            lowLink[node.retag(Int.self)] = min(
                                lowLink[node.retag(Int.self)],
                                nodeIndex[adjacent.retag(Int.self)]
                            )
                        }

                    }

                    if pushedChild {
                        continue
                    }

                    callStack.removeLast()

                    if lowLink[node.retag(Int.self)] == nodeIndex[node.retag(Int.self)] {

                        var component = [Graph.Node<Tag>]()
                        repeat {
                            guard let w = sccStack.pop() else { break }
                            onStack[w.retag(Bit.self)] = false
                            component.append(w)
                        } while component.last != frame.node
                        components.append(component)
                    }

                    if let parent = callStack.last?.node {
                        lowLink[parent.retag(Int.self)] = min(
                            lowLink[parent.retag(Int.self)],
                            lowLink[node.retag(Int.self)]
                        )
                    }
                }
            }

            return components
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
            var candidates: [(edge: Graph.Edge<Tag>, weight: Weight)] = []
            candidates.reserveCapacity(Int(bitPattern: graph.count))
            for source in graph.nodes {
                let payload = graph.storage[source]
                for (position, target) in extract.adjacent(payload).enumerated() {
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
            edges.reserveCapacity(Int(bitPattern: graph.count))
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
