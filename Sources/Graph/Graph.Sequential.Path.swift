#if Algorithms
    public import Array
    public import Tagged
    public import Buffer
    public import Buffer_Linear
    public import Buffer_Ring
    public import Heap
    public import Memory
    public import Ordinal
    public import Queue
    public import Storage

    extension Graph.Sequential {

        @inlinable
        public func path<Adjacent: Swift::Sequence<Graph.Node<Tag>>>(
            using extract: Graph.Adjacency.Extract<Payload, Tag, Adjacent>
        ) -> Path<Adjacent> {
            Path(graph: self, extract: extract)
        }

        @frozen
        public struct Path<Adjacent: Swift::Sequence<Graph.Node<Tag>>> {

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
        public var path: Path<[Graph.Node<Tag>]> {
            path(using: .list)
        }
    }

    extension Graph.Sequential.Path {

        @inlinable
        public func exists(from source: Graph.Node<Tag>, to target: Graph.Node<Tag>) -> Bool {
            let count = graph.count
            guard target < count else { return false }
            if source == target { return true }

            let visited = Graph.Marks<Tag>(count: count)
            var queue = __Queue<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Ring>()
            if visited.insert(source) { queue.enqueue(source) }

            while let node = queue.dequeue(), let payload = graph[node] {
                for adjacent in extract.adjacent(payload) {
                    if adjacent == target { return true }
                    if visited.insert(adjacent) { queue.enqueue(adjacent) }
                }
            }

            return false
        }
    }

    extension Graph.Sequential.Path {

        @inlinable
        public func shortest(
            from source: Graph.Node<Tag>,
            to target: Graph.Node<Tag>
        ) -> [Graph.Node<Tag>]? {
            let count = graph.count
            guard target < count else { return nil }
            if source == target { return [source] }

            let visited = Graph.Marks<Tag>(count: count)
            var predecessors = Graph.Table<Tag, Graph.Node<Tag>?>(repeating: nil, count: count)
            var queue = __Queue<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Ring>()
            if visited.insert(source) { queue.enqueue(source) }

            while let node = queue.dequeue(), let payload = graph[node] {
                for adjacent in extract.adjacent(payload) where visited.insert(adjacent) {
                    predecessors.update(adjacent) { $0 = node }
                    queue.enqueue(adjacent)
                    if adjacent == target {
                        var path = [target]
                        var current = target
                        while let previous = predecessors[current].flatMap({ $0 }) {
                            path.append(previous)
                            current = previous
                        }
                        path.reverse()
                        return path
                    }
                }
            }

            return nil
        }
    }

    extension Graph.Sequential.Path {

        @inlinable
        public func distances<Weight: Swift::Comparable & AdditiveArithmetic>(
            from source: Graph.Node<Tag>,
            weight: (Payload, Graph.Edge<Tag>) -> Weight
        ) throws(Graph.Edge<Tag>.Error) -> Graph.Distances<Tag, Weight> {
            let count = graph.count
            var distances = Graph.Distances<Tag, Weight>(source: source, count: count)

            var heap = Heap<Graph.Distances<Tag, Weight>.Entry>()
            distances.weights.update(source) { $0 = .zero }
            heap.push(.init(node: source, distance: .zero))

            while let entry = heap.pop() {
                guard distances[entry.node] == entry.distance, let payload = graph[entry.node] else { continue }

                for (position, target) in extract.adjacent(payload).enumerated() where target < count {
                    let edge = Graph.Edge(source: entry.node, target: target, position: Ordinal(UInt(position)))
                    let step = weight(payload, edge)
                    guard step >= .zero else { throw .negative(edge) }

                    let distance = entry.distance + step
                    if let known = distances[target], known <= distance { continue }
                    distances.weights.update(target) { $0 = distance }
                    distances.predecessors.update(target) { $0 = edge }
                    heap.push(.init(node: target, distance: distance))
                }
            }

            return distances
        }

        @inlinable
        public func weighted<Weight: Swift::Comparable & AdditiveArithmetic>(
            from source: Graph.Node<Tag>,
            to target: Graph.Node<Tag>,
            weight: (Payload, Graph.Edge<Tag>) -> Weight
        ) throws(Graph.Edge<Tag>.Error) -> (path: [Graph.Node<Tag>], distance: Weight)? {
            let distances = try self.distances(from: source, weight: weight)
            guard let distance = distances[target], let path = distances.path(to: target) else { return nil }
            return (path, distance)
        }
    }
#endif
