import Foundation
import SwiftNetworking

/// A pre-recorded sequence of SSE wire lines for use with ``MockNetworkSession``.
///
/// Build a script using `.events(_:)` to convert ``ServerSentEvent`` values automatically, or
/// `.lines(_:)` for raw `text/event-stream` line strings. Register the result with
/// ``MockNetworkSession/stubServerSentEvents(_:_:)``.
///
/// ```swift
/// let event = ServerSentEvent(event: .init("update"), data: #"{"price": 42}"#)
/// session.stubServerSentEvents(.any, .events([event]))
/// ```
public struct MockServerSentEventsScript: Sendable {

    // MARK: - Properties

    /// The ordered sequence of wire lines (or errors) the mock task will emit.
    public let lines: [Result<String, SwiftNetworkingError>]

    // MARK: - Initializer

    /// Creates a script with the given line sequence.
    ///
    /// - Parameter lines: Ordered `text/event-stream` lines, or errors that terminate the stream.
    public init(lines: [Result<String, SwiftNetworkingError>]) {
        self.lines = lines
    }
}

// MARK: - Builders
extension MockServerSentEventsScript {

    /// Returns a script built from raw `text/event-stream` wire-format lines.
    ///
    /// - Parameter lines: The lines to emit verbatim. Include empty strings to mark event boundaries.
    public static func lines(_ lines: [String]) -> MockServerSentEventsScript {
        MockServerSentEventsScript(lines: lines.map { .success($0) })
    }

    /// Returns a script built by converting the given events to `text/event-stream` wire format.
    ///
    /// Each ``ServerSentEvent`` is serialised into its `id:`, `event:`, `retry:`, and `data:` lines
    /// followed by an empty line, exactly as a real SSE server would send them.
    ///
    /// - Parameter events: The events to serialise and emit.
    public static func events(_ events: [ServerSentEvent]) -> MockServerSentEventsScript {
        lines(events.flatMap(Self.wireLines))
    }

    /// Returns a new script with the given error appended after all existing lines.
    ///
    /// The error is thrown from the event stream after all queued lines have been consumed.
    ///
    /// - Parameter error: The error to inject.
    public func failing(with error: SwiftNetworkingError) -> MockServerSentEventsScript {
        MockServerSentEventsScript(lines: lines + [.failure(error)])
    }
}

// MARK: - Wire format
extension MockServerSentEventsScript {

    private static func wireLines(for event: ServerSentEvent) -> [String] {

        var lines: [String] = []

        if let id = event.id {
            lines.append("id: \(id.rawValue)")
        }
        if let type = event.event {
            lines.append("event: \(type.rawValue)")
        }
        if let retry = event.retry {
            lines.append("retry: \(retry.milliseconds)")
        }
        for dataLine in event.data.split(separator: "\n", omittingEmptySubsequences: false) {
            lines.append("data: \(dataLine)")
        }

        lines.append("")
        return lines
    }
}

// MARK: - Duration milliseconds
private extension Duration {

    var milliseconds: Int64 {
        components.seconds * 1000 + components.attoseconds / 1_000_000_000_000_000
    }
}
