#if Algorithms
    public import Array
    public import Tagged
    public import Bit_Vector
    public import Buffer
    public import Buffer_Linear
    public import Buffer_Ring
    public import Collection
    public import Heap
    public import Memory
    public import Buffer_Sharing
    public import Ordinal
    public import Queue
    public import Storage
    import Vector
    public import Fixed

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
            guard count > .zero else { return false }

            guard source < count else { return false }
            guard target < count else { return false }

            if source == target { return true }

            let visited = Bit.Vector(capacity: count.retag(Bit.self))
            var queue = __Queue<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Ring>()

            visited[source.retag(Bit.self)] = true
            queue.enqueue(source)

            while let node = queue.dequeue() {
                let payload = graph.storage[node]
                for adjacent in extract.adjacent(payload) {
                    if adjacent == target {
                        return true
                    }
                    let adjIdx = adjacent.retag(Bit.self)
                    if !visited[adjIdx] {
                        visited[adjIdx] = true
                        queue.enqueue(adjacent)
                    }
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
            guard count > .zero else { return nil }

            guard source < count else { return nil }
            guard target < count else { return nil }

            if source == target { return [source] }

            let visited = Bit.Vector(capacity: count.retag(Bit.self))
            var predecessors = __Fixed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>?>>.Linear.Bounded>(
                repeating: nil,
                count: count.retag((Graph.Node<Tag>?).self)
            )
            var queue = __Queue<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>>>.Ring>()

            visited[source.retag(Bit.self)] = true
            queue.enqueue(source)

            while let node = queue.dequeue() {
                let payload = graph.storage[node]
                for adjacent in extract.adjacent(payload) {
                    let adjIdx = adjacent.retag(Bit.self)
                    if !visited[adjIdx] {
                        visited[adjIdx] = true
                        predecessors[adjacent.retag((Graph.Node<Tag>?).self)] = node
                        queue.enqueue(adjacent)

                        if adjacent == target {

                            return reconstructPath(
                                to: target,
                                predecessors: predecessors,
                                source: source
                            )
                        }
                    }
                }
            }

            return nil
        }

        @usableFromInline
        func reconstructPath(
            to target: Graph.Node<Tag>,
            predecessors: borrowing __Fixed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Tag>?>>.Linear.Bounded>,
            source: Graph.Node<Tag>
        ) -> [Graph.Node<Tag>] {
            var path = [Graph.Node<Tag>]()
            var current: Graph.Node<Tag>? = target

            while let node = current {
                path.append(node)
                if node == source { break }
                current = predecessors[node.retag((Graph.Node<Tag>?).self)]
            }

            path.reverse()
            return path
        }
    }

    extension Graph.Sequential.Path {

        @inlinable
        public func distances<Weight: Swift::Comparable & AdditiveArithmetic>(
            from source: Graph.Node<Tag>,
            weight: (Payload, Graph.Edge<Tag>) -> Weight
        ) throws(Graph.Edge<Tag>.Error) -> Graph.Distances<Tag, Weight> {
            var distances = Graph.Distances<Tag, Weight>(source: source, count: Int(bitPattern: graph.count))
            guard source < graph.count else { return distances }

            var heap = Heap<Graph.Distances<Tag, Weight>.Entry>()
            distances.weights[Int(bitPattern: source)] = .zero
            heap.push(.init(node: source, distance: .zero))

            while let entry = heap.pop() {
                guard distances.weights[unchecked: entry.node] == entry.distance else { continue }

                let payload = graph.storage[entry.node]
                for (position, target) in extract.adjacent(payload).enumerated() {
                    let edge = Graph.Edge(source: entry.node, target: target, position: Ordinal(UInt(position)))
                    let step = weight(payload, edge)
                    guard step >= .zero else { throw .negative(edge) }

                    let distance = entry.distance + step
                    if let known = distances.weights[unchecked: target], known <= distance { continue }
                    distances.weights[Int(bitPattern: target)] = distance
                    distances.predecessors[Int(bitPattern: target)] = edge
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
