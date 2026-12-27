public import Array
internal import Buffer
public import Buffer_Linear
internal import Buffer_Ring
public import Buffer_Sharing
public import Collection
import Index
internal import Memory
public import Ordinal
internal import Storage
internal import Store
public import Tagged
internal import Vector

#if Algorithms
    public import Fixed
#endif

extension Graph {

    @frozen
    public struct Sequential<Tag: ~Copyable & ~Escapable, Payload> {

        public let storage: Tagged<Tag, Array<Payload>.Shared>

        @usableFromInline
        init(storage: Tagged<Tag, Array<Payload>.Shared>) {
            self.storage = storage
        }
    }
}

extension Graph.Sequential where Tag: ~Copyable & ~Escapable {

    @inlinable
    public var count: Graph.Node<Tag>.Count {
        storage.count
    }

    @inlinable
    public var isEmpty: Bool { storage.isEmpty }

    @inlinable
    public subscript(node: Graph.Node<Tag>) -> Payload {
        storage[node]
    }

    @inlinable
    public var nodes: some Swift::Collection<Graph.Node<Tag>> {
        (0..<UInt(Int(bitPattern: count))).lazy.map { Graph.Node<Tag>(_unchecked: Ordinal($0)) }
    }
}

extension Graph.Sequential: Sendable where Tag: ~Copyable & ~Escapable, Payload: Sendable {}

extension Graph.Sequential: Swift.Equatable where Tag: ~Copyable & ~Escapable, Payload: Swift.Equatable {}
extension Graph.Sequential: Swift.Hashable where Tag: ~Copyable & ~Escapable, Payload: Swift.Hashable {}

#if Algorithms
    extension Graph.Sequential {

        @inlinable
        func column<Element>(repeating element: Element) -> Fixed<Element> {
            do throws(Fixed<Element>.Error) {
                return try Fixed<Element>(repeating: element, count: count.retag(Element.self))
            } catch {
                preconditionFailure("Graph.Sequential: a column over the nodes does not fit in the address space")
            }
        }
    }
#endif
