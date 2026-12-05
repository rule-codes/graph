#if Algorithms
    public import Array
    public import Bit_Vector
    public import Buffer
    public import Buffer_Linear
    public import Collection
    public import Hash_Table_Indexed
    public import Hash_Table
    public import Memory
    public import Buffer_Sharing
    internal import Set
    public import Set_Ordered
    public import Stack
    public import Storage
    public import Tagged
    import Vector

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
