public import Array
public import Index

extension Graph {

    public typealias Node<Tag: ~Copyable & ~Escapable> = Index::Index<Tag>

    @available(*, deprecated, message: "rewrite: Graph.Node<$0>")
    public typealias Index<Tag: ~Copyable & ~Escapable> = Graph.Node<Tag>
}
