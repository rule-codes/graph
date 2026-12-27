#if (os(macOS) || os(Linux)) && !DEBUG
    import Buffer
    import Buffer_Linear
    import Graph
    import Hash_Table
    import Hash_Table_Indexed
    import Memory
    import Set_Ordered
    import Storage

    enum Counted {}

    extension Allocations {
        typealias Node = Graph.Node<Counted>
        typealias List = Graph.Adjacency.List<Counted>
        typealias Nodes = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Node>>.Linear>>

        static func diamond() throws -> (graph: Graph.Sequential<Counted, List>, a: Node, b: Node, c: Node, d: Node) {
            var builder = Graph.Sequential<Counted, List>.Builder()
            let d = builder.allocate(List())
            let b = builder.allocate(List(adjacent: [d]))
            let c = builder.allocate(List(adjacent: [d]))
            let a = builder.allocate(List(adjacent: [b, c]))
            return (try builder.build(), a, b, c, d)
        }

        static func nodes(_ elements: Node...) -> Nodes {
            var set = Nodes()
            for element in elements {
                _ = set.insert(element)
            }
            return set
        }
    }
#endif
