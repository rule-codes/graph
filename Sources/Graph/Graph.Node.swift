public import Array
public import Index

extension Graph {

    public typealias Node<Tag: ~Copyable & ~Escapable> = Index::Index<Tag>

    @available(*, deprecated, renamed: "Graph.Node")
    public typealias Index<Tag: ~Copyable & ~Escapable> = Graph.Node<Tag>
}
