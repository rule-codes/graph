#if Algorithms
    import Buffer
    import Buffer_Linear
    import Graph
    import Hash_Table_Indexed
    import Hash_Table
    import Memory
    import Ordinal
    import Set_Ordered
    import Storage
    import Tagged
    import Testing

    private enum Fixture {}

    private func orderedSet(
        _ nodes: Graph.Node<Fixture>...
    ) -> __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Fixture>>>.Linear>> {
        var set = __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Graph.Node<Fixture>>>.Linear>>()
        for node in nodes {
            _ = set.insert(node)
        }
        return set
    }

    extension Graph {
        @Suite
        struct Payloads {
            @Test
            func `Payload mapping preserves node count`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b, c]))

                let graph = try builder.build()

                let mapped = graph.transform.payloads { $0.adjacent.count }

                #expect(mapped.count == graph.count)
                #expect(mapped.count == 3)
                #expect(mapped[unchecked: a] == 2)
                #expect(mapped[unchecked: b] == 1)
                #expect(mapped[unchecked: c] == 0)
            }

            @Test
            func `Payload mapping on empty graph`() throws {
                let builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()
                let graph = try builder.build()

                let mapped = graph.transform.payloads { $0.adjacent.count }

                #expect(mapped.count == 0)
                #expect(mapped.isEmpty)
            }

            @Test
            func `Payload mapping changes payload type`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [a]))

                let graph = try builder.build()

                let mapped: Graph.Sequential<Fixture, String> = graph.transform.payloads { payload in
                    "edges: \(payload.adjacent.count)"
                }

                #expect(mapped[unchecked: a] == "edges: 0")
                #expect(mapped[unchecked: b] == "edges: 1")
            }
        }
    }

    extension Graph {
        @Suite
        struct Subgraph {
            @Test
            func `Induced subgraph drops edges to excluded nodes`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let d = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let c = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b, c]))

                let graph = try builder.build()

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet(a, b))

                #expect(subgraph != nil)
                #expect(subgraph!.count == 2)

                for node in subgraph!.nodes {
                    let payload = subgraph![unchecked: node]
                    for adjacent in payload.adjacent {
                        #expect(adjacent < subgraph!.count)
                    }
                }
            }

            @Test
            func `Induced subgraph remaps to sequential IDs`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let d = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let c = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c, d]))
                _ = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet(b, c, d))

                #expect(subgraph != nil)
                #expect(subgraph!.count == 3)

                for node in subgraph!.nodes {
                    let payload = subgraph![unchecked: node]
                    for adjacent in payload.adjacent {
                        #expect(adjacent < 3)
                    }
                }
            }

            @Test
            func `Induced subgraph returns nil for invalid nodes`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))
                _ = builder.allocate(Graph.Adjacency.List(adjacent: [a]))

                let graph = try builder.build()

                let invalidNode = Graph.Node<Fixture>(_unchecked: Ordinal(999))

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet(a, invalidNode))

                #expect(subgraph == nil)
            }

            @Test
            func `Induced subgraph on all nodes returns equivalent graph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let b = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet(a, b))

                #expect(subgraph != nil)
                #expect(subgraph!.count == graph.count)

                var originalEdges = 0
                var subgraphEdges = 0

                for node in graph.nodes {
                    originalEdges += graph[unchecked: node].adjacent.count
                }
                for node in subgraph!.nodes {
                    subgraphEdges += subgraph![unchecked: node].adjacent.count
                }

                #expect(subgraphEdges == originalEdges)
            }

            @Test
            func `Induced subgraph on empty set returns empty graph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                _ = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet())

                #expect(subgraph != nil)
                #expect(subgraph!.count == 0)
                #expect(subgraph!.isEmpty)
            }

            @Test
            func `Induced subgraph preserves edges within subgraph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet(a, b))

                #expect(subgraph != nil)
                #expect(subgraph!.count == 2)

                var totalEdges = 0
                for node in subgraph!.nodes {
                    totalEdges += subgraph![unchecked: node].adjacent.count
                }

                #expect(totalEdges == 1)
            }
        }
    }

    private struct NamedPayload {
        let name: String
        let successors: [Graph.Node<Fixture>]
    }

    extension NamedPayload {

        static var remap: Graph.Remappable.Remap<NamedPayload, Fixture> {
            Graph.Remappable.Remap { payload, transform in
                NamedPayload(name: payload.name, successors: payload.successors.compactMap(transform))
            }
        }
    }

    extension Graph {
        @Suite
        struct Remapping {
            @Test
            func `Remap subgraph drops edges to excluded nodes, like the adjacency-list overload`() {
                var builder = Graph.Sequential<Fixture, NamedPayload>.Builder()

                let d = builder.allocate(NamedPayload(name: "D", successors: []))
                let b = builder.allocate(NamedPayload(name: "B", successors: [d]))
                let c = builder.allocate(NamedPayload(name: "C", successors: [d]))
                let a = builder.allocate(NamedPayload(name: "A", successors: [b, c]))

                let graph = builder.build()

                let subgraph = graph.transform.subgraph(inducedBy: orderedSet(a, b), using: NamedPayload.remap)

                #expect(subgraph != nil)
                #expect(subgraph!.count == 2)

                let newB = Graph.Node<Fixture>(_unchecked: Ordinal(0))
                let newA = Graph.Node<Fixture>(_unchecked: Ordinal(1))
                #expect(subgraph![unchecked: newB].name == "B")
                #expect(subgraph![unchecked: newB].successors.isEmpty)
                #expect(subgraph![unchecked: newA].name == "A")
                #expect(subgraph![unchecked: newA].successors == [newB])
            }

            @Test
            func `Remap subgraph returns nil for invalid nodes`() {
                var builder = Graph.Sequential<Fixture, NamedPayload>.Builder()

                let a = builder.allocate(NamedPayload(name: "A", successors: []))
                let graph = builder.build()

                let invalidNode = Graph.Node<Fixture>(_unchecked: Ordinal(999))
                #expect(graph.transform.subgraph(inducedBy: orderedSet(a, invalidNode), using: NamedPayload.remap) == nil)
            }
        }
    }
#endif
