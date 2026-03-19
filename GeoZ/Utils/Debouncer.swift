import Foundation

actor Debouncer {
    private let delay: UInt64
    private var task: Task<Void, Never>?

    init(delayMilliseconds: UInt64) {
        delay = delayMilliseconds * 1_000_000
    }

    func schedule(_ operation: @escaping @Sendable () async -> Void) {
        task?.cancel()
        task = Task {
            try? await Task.sleep(nanoseconds: delay)
            guard !Task.isCancelled else { return }
            await operation()
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
    }
}
