//
//  AsyncRetryHelper.swift
//  UEXiOS
//

import Foundation

/// Runs an async operation and retries once after a delay if the error is 401, cancellation, or URL cancelled.
/// Use in ViewModels/Repositories instead of duplicating retry logic.
enum AsyncRetryHelper {
    private static let defaultDelayNanoseconds: UInt64 = 600_000_000

    /// - Parameters:
    ///   - retrying: Pass `true` only when calling recursively after a retryable failure.
    ///   - delayNanoseconds: Delay before retry (default 0.6s).
    ///   - operation: The async operation to run.
    /// - Returns: The result of `operation`, or throws after at most one retry.
    static func withRetryOnce<T>(
        retrying: Bool = false,
        delayNanoseconds: UInt64 = defaultDelayNanoseconds,
        operation: () async throws -> T
    ) async throws -> T {
        do {
            return try await operation()
        } catch {
            guard !retrying else { throw error }
            let isRetryable = error is CancellationError
                || (error as? URLError)?.code == .cancelled
                || (error as? APIError)?.statusCode == 401
            guard isRetryable else { throw error }
            try? await Task.sleep(nanoseconds: delayNanoseconds)
            return try await withRetryOnce(retrying: true, delayNanoseconds: delayNanoseconds, operation: operation)
        }
    }
}
