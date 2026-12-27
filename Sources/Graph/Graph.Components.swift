#if Algorithms
    public import Buffer_Linear
    public import Ordinal
    public import Stack
    public import Tagged

    extension Graph {

        @usableFromInline
        struct Components<Tag: ~Copyable & ~Escapable>: ~Copyable {

            @usableFromInline
            var order: Graph.Table<Tag, Int>

            @usableFromInline
            var last = 0

            @usableFromInline
            var path: Stack<Graph.Node<Tag>>

            @usableFromInline
            var closed: [[Graph.Node<Tag>]] = []

            @inlinable
            init(count: Graph.Node<Tag>.Count) {
                self.order = Graph.Table(repeating: 0, count: count)
                self.path = Stack()
            }
        }
    }

    extension Graph.Components where Tag: ~Copyable & ~Escapable {

        @inlinable
        mutating func open(_ node: Graph.Node<Tag>) -> Int {
            last += 1
            let position = last
            order.update(node) { $0 = position }
            path.push(node)
            return position
        }

        @inlinable
        mutating func close(_ node: Graph.Node<Tag>) {
            var component: [Graph.Node<Tag>] = []
            while let member = path.pop() {
                order.update(member) { $0 = .max }
                component.append(member)
                if member == node { break }
            }
            closed.append(component)
        }
    }
#endif
