import Foundation

extension SessionClient {

    // MARK: - Server-sent events

    /// Opens a Server-Sent Events connection for the given request.
    ///
    /// Renders the request, applies authentication if configured, automatically adds
    /// `Accept: text/event-stream` if absent, and returns a ``ServerSentEventsConnection``
    /// ready for ``ServerSentEventsConnection/open()``:
    ///
    /// ```swift
    /// let connection = try await client.serverSentEvents(PriceStreamRequest())
    /// let stream = connection.events
    ///
    /// await connection.open()
    ///
    /// for try await event in stream {
    ///     print(event.data)
    /// }
    /// ```
    ///
    /// - Parameter request: The request to use to open the SSE stream.
    /// - Returns: A ``ServerSentEventsConnection`` backed by the session's SSE task.
    /// - Throws: ``SwiftNetworkingError`` if the request cannot be prepared or authentication fails.
    ///
    /// - SeeAlso: ``ServerSentEventsConnection``, ``ServerSentEvent``
    public func serverSentEvents(
        _ request: consuming some Request
    ) async throws(SwiftNetworkingError) -> ServerSentEventsConnection<Session.ServerSentEventsTask> {

        let (prepared, _, preferences) = try Renderer().prepare(
            consume request,
            configuration: _configuration
        )
        var outgoing: PreparedRequest

        if let authentication = preferences.requestAuthentication {
            outgoing = try await authentication.authenticate(prepared)
        } else {
            outgoing = prepared
        }

        if outgoing.headers?.values(forKey: .accept) == nil {
            outgoing.headers = (outgoing.headers ?? Headers())
                .appending(
                    key: .accept,
                    value: ContentType.eventStream
                )
        }

        let task = session.serverSentEventsTask(for: outgoing)
        return ServerSentEventsConnection(task: task)
    }
}
