#if Algorithms
    extension Graph.Traversal.Topological where Tag: ~Copyable & ~Escapable {

        @usableFromInline
        enum Phase {
            case unvisited
            case visiting
            case visited
        }
    }
#endif
