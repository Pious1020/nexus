import Foundation

final class Debouncer {
    private let delayNanoseconds: UInt64
    private var task: Task<Void, Never>?

    init(delay: TimeInterval = 0.35) {
        self.delayNanoseconds = UInt64(delay * 1_000_000_000)
    }

    func schedule(_ action: @escaping () async -> Void) {
        task?.cancel()
        task = Task {
            try? await Task.sleep(nanoseconds: delayNanoseconds)
            guard !Task.isCancelled else { return }
            await action()
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
    }
}
