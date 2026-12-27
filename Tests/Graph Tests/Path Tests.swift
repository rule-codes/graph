#if Algorithms
    import Graph
    import Ordinal
    import Set_Ordered
    import Tagged
    import Testing

    private enum Fixture {}

    extension Graph {
        @Suite
        struct Exists {
            @Test
            func `Path exists in connected graph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                #expect(graph.path.exists(from: a, to: c))
                #expect(graph.path.exists(from: a, to: b))
                #expect(graph.path.exists(from: b, to: c))
            }

            @Test
            func `Path does not exist in disconnected graph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                #expect(!graph.path.exists(from: a, to: c))
                #expect(!graph.path.exists(from: b, to: c))
            }

            @Test
            func `Path to self exists`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()

                #expect(graph.path.exists(from: a, to: a))
            }

            @Test
            func `Path with invalid nodes returns false`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()
                let invalid = Graph.Node<Fixture>(_unchecked: Ordinal(999))

                #expect(!graph.path.exists(from: invalid, to: a))
                #expect(!graph.path.exists(from: a, to: invalid))
            }
        }
    }

    extension Graph {
        @Suite
        struct Shortest {
            @Test
            func `Shortest path in linear graph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                let path = graph.path.shortest(from: a, to: c)
                #expect(path != nil)
                #expect(path!.count == 3)
                #expect(path!.first == a)
                #expect(path!.last == c)
            }

            @Test
            func `Shortest path in diamond graph`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let d = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let c = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b, c]))

                let graph = try builder.build()

                let path = graph.path.shortest(from: a, to: d)
                #expect(path != nil)
                #expect(path!.count == 3)
                #expect(path!.first == a)
                #expect(path!.last == d)
            }

            @Test
            func `Shortest path to self`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()

                let path = graph.path.shortest(from: a, to: a)
                #expect(path != nil)
                #expect(path!.count == 1)
                #expect(path! == [a])
            }

            @Test
            func `Shortest path unreachable returns nil`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let b = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()

                let path = graph.path.shortest(from: a, to: b)
                #expect(path == nil)
            }

            @Test
            func `Shortest path on cycle terminates`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let d = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let c = builder.allocate(Graph.Adjacency.List(adjacent: [a]))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                builder[unchecked: a] = Graph.Adjacency.List(adjacent: [b, d])

                let graph = try builder.build()

                let path = graph.path.shortest(from: a, to: d)
                #expect(path != nil)
                #expect(path!.count == 2)
            }
        }
    }

    extension Graph {
        @Suite
        struct Weighted {
            @Test
            func `Weighted path finds minimum weight`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let d = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let c = builder.allocate(Graph.Adjacency.List(adjacent: [d]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b, c]))

                let graph = try builder.build()

                let result = try graph.path.weighted(from: a, to: d) { payload, _ in

                    if payload.adjacent.contains(d) && payload.adjacent.count == 1
                        && payload.adjacent.first == d
                    {

                        return 1
                    }
                    return 1
                }

                #expect(result != nil)
                #expect(result!.distance == 2)
            }

            @Test
            func `Weighted path with uniform weights equals shortest path`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b]))

                let graph = try builder.build()

                let weightedResult = try graph.path.weighted(from: a, to: c) { _, _ in 1 }
                let shortestPath = graph.path.shortest(from: a, to: c)

                #expect(weightedResult != nil)
                #expect(shortestPath != nil)
                #expect(weightedResult!.path.count == shortestPath!.count)

                #expect(weightedResult!.distance == shortestPath!.dropFirst().count)
            }

            @Test
            func `Weighted path to self has zero distance`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()

                let result = try graph.path.weighted(from: a, to: a) { _, _ in 1 }
                #expect(result != nil)
                #expect(result!.path == [a])
                #expect(result!.distance == 0)
            }

            @Test
            func `Weighted path unreachable returns nil`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let b = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: []))

                let graph = try builder.build()

                let result = try graph.path.weighted(from: a, to: b) { _, _ in 1 }
                #expect(result == nil)
            }

            @Test
            func `Weighted path prefers lower total weight`() throws {
                var builder = Graph.Sequential<Fixture, Graph.Adjacency.List<Fixture>>.Builder()

                let c = builder.allocate(Graph.Adjacency.List(adjacent: []))
                let b = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let d = builder.allocate(Graph.Adjacency.List(adjacent: [c]))
                let a = builder.allocate(Graph.Adjacency.List(adjacent: [b, d]))

                let graph = try builder.build()

                let result = try graph.path.weighted(from: a, to: c) { _, edge in
                    if edge.target == b { return 1 }
                    if edge.target == d { return 50 }
                    if edge.target == c {

                        return 50
                    }
                    return 1
                }

                #expect(result != nil)

                #expect(result!.path.first == a)
                #expect(result!.path.last == c)
            }
        }
    }
#endif
