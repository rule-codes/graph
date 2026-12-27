#if Algorithms
    import Cardinal
    import Graph
    import Testing

    private enum Held {}

    private final class Token {
        let successors: [Graph.Node<Held>]

        init(successors: [Graph.Node<Held>]) {
            self.successors = successors
        }
    }

    @Suite
    struct `Graph.Traversal.First Tests` {
        private static func line() -> (graph: Graph.Sequential<Held, Token>, root: Graph.Node<Held>, last: Token) {
            var builder = Graph.Sequential<Held, Token>.Builder()
            let last = Token(successors: [])
            let end = builder.allocate(last)
            let root = builder.allocate(Token(successors: [end]))
            return (builder.build(), root, last)
        }

        @Test
        func `A breadth first traversal lets go of the last payload it gave`() {
            weak var last: Token?
            do {
                let line = Self.line()
                last = line.last
                var traversal = line.graph.traverse.first(using: .init { $0.successors }).breadth(from: line.root)
                let counts = (
                    traversal.next(maximumCount: Cardinal.one).count,
                    traversal.next(maximumCount: Cardinal.one).count,
                    traversal.next(maximumCount: Cardinal.one).count
                )
                #expect(counts == (1, 1, 0))
            }
            #expect(last == nil)
        }

        @Test
        func `A depth first traversal lets go of the last payload it gave`() {
            weak var last: Token?
            do {
                let line = Self.line()
                last = line.last
                var traversal = line.graph.traverse.first(using: .init { $0.successors }).depth(from: line.root)
                let counts = (
                    traversal.next(maximumCount: Cardinal.one).count,
                    traversal.next(maximumCount: Cardinal.one).count,
                    traversal.next(maximumCount: Cardinal.one).count
                )
                #expect(counts == (1, 1, 0))
            }
            #expect(last == nil)
        }
    }
#endif
