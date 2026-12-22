internal import Array
extension Graph.Default {

    @frozen
    public struct Value<Payload> {
        @usableFromInline
        let _default: Payload

        @inlinable
        public init(_ value: Payload) {
            self._default = value
        }
    }
}

extension Graph.Default.Value {
    @inlinable
    public var value: Payload { _default }
}

extension Graph.Default.Value: Swift.Sendable where Payload: Swift.Sendable {}
extension Graph.Default.Value: Swift.Equatable where Payload: Swift.Equatable {}
extension Graph.Default.Value: Swift.Hashable where Payload: Swift.Hashable {}
