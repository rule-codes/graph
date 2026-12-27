#if Algorithms
    internal import Array

    extension Graph.Traversal.First {

        @safe
        @usableFromInline
        final class Slot<Element> {
            @usableFromInline
            let pointer: UnsafeMutablePointer<Element>

            @usableFromInline
            var isInitialized: Bool = false

            @usableFromInline
            init() {
                unsafe pointer = .allocate(capacity: 1)
            }

            deinit {
                if isInitialized {
                    unsafe pointer.deinitialize(count: 1)
                }
                unsafe pointer.deallocate()
            }
        }
    }

    extension Graph.Traversal.First.Slot {

        @usableFromInline
        func store(_ element: Element) {
            if isInitialized {
                unsafe pointer.pointee = element
            } else {
                unsafe pointer.initialize(to: element)
                isInitialized = true
            }
        }
    }
#endif
