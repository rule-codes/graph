public import Index

public enum Graph {}

extension Graph {

    public typealias Node<Tag: ~Copyable & ~Escapable> = Index::Index<Tag>
}
