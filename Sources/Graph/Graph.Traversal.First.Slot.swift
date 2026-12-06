#if Algorithms
    internal import Array

    extension Graph.Traversal.First {

        /// The one element a traversal's chunk span points at, kept alive between calls.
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
#endif
