extension Graph.Sequential.Builder {

    public enum Error: Swift.Error {
        case absent(Graph.Node<Tag>)
        case dangling(Graph.Edge<Tag>)
    }
}

extension Graph.Sequential.Builder.Error: Swift.Equatable {}
extension Graph.Sequential.Builder.Error: Swift.Hashable {}
