#if Algorithms
    public import Tagged

    extension Graph.Components where Tag: ~Copyable & ~Escapable {

        @usableFromInline
        struct Frame<Successors: IteratorProtocol<Graph.Node<Tag>>> {

            @usableFromInline
            let node: Graph.Node<Tag>

            @usableFromInline
            let order: Int

            @usableFromInline
            var low: Int

            @usableFromInline
            var successors: Successors

            @inlinable
            init(node: Graph.Node<Tag>, order: Int, successors: Successors) {
                self.node = node
                self.order = order
                self.low = order
                self.successors = successors
            }
        }
    }
#endif
