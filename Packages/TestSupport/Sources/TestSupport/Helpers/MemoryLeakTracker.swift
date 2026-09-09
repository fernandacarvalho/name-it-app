import Foundation
import Testing

/// Fails a test when an object the SUT graph should have released is still
/// alive after the test body returns.
///
/// A suite holds one of these as a stored property and hands it every object
/// `makeSUT` built — the SUT and each spy. Because suites are `struct`s, the
/// tracker is released with the suite instance at the end of each test, and
/// its `deinit` is what runs the check.
///
/// Tracking is by weak reference, so a retain cycle inside the SUT (a
/// closure capturing `self` strongly, a delegate held with `let`) leaves the
/// object alive here and gets reported against the `makeSUT` call site.
public final class MemoryLeakTracker {
    private struct TrackedObject {
        let objectType: String
        let sourceLocation: SourceLocation
        let ref: () -> AnyObject?
    }

    private var trackedObjects: [TrackedObject] = []

    public init() {}

    deinit {
        // `Issue.record` and the objects being checked are frequently
        // MainActor-bound; a `deinit` inherits no isolation, so hop first.
        if !Thread.isMainThread {
            DispatchQueue.main.sync {}
        }
        checkForMemoryLeaks()
    }

    /// Registers objects to be checked when this tracker is released.
    /// `sourceLocation` defaults to the caller, so a failure points at the
    /// `makeSUT` that built the leaking object rather than at this file.
    public func trackForMemoryLeaks(
        _ objects: [AnyObject],
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        for object in objects {
            weak let weakRef = object

            trackedObjects.append(TrackedObject(
                objectType: String(describing: type(of: object)),
                sourceLocation: sourceLocation,
                ref: { weakRef }
            ))
        }
    }

    private func checkForMemoryLeaks() {
        for tracked in trackedObjects where tracked.ref() != nil {
            Issue.record(
                "Memory leak detected: \(tracked.objectType) was not deallocated.",
                sourceLocation: tracked.sourceLocation
            )
        }
    }
}
