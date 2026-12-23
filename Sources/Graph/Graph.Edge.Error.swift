#if Algorithms
    extension Graph.Edge where Tag: ~Copyable & ~Escapable {

        public enum Error: Swift.Error {
            case negative(Graph.Edge<Tag>)
        }
    }

    extension Graph.Edge.Error: Swift.Equatable where Tag: ~Copyable & ~Escapable {}
    extension Graph.Edge.Error: Swift.Hashable where Tag: ~Copyable & ~Escapable {}
#endif
