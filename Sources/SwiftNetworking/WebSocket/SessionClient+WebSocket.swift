import Foundation

extension SessionClient {

    // MARK: - WebSocket

    /// Opens a WebSocket connection for the given request.
    ///
    /// Renders the request, applies any configured authentication, and returns a
    /// ``WebSocketConnection`` ready for ``WebSocketConnection/open()``:
    ///
    /// ```swift
    /// let connection = try await client.webSocket(
    ///     ChatRequest(),
    ///     sending: ChatMessage.self,
    ///     receiving: ChatEvent.self,
    ///     keepalive: WebSocketKeepalive(interval: .seconds(30))
    /// )
    /// await connection.open()
    /// ```
    ///
    /// - Parameters:
    ///   - request: The request to use for the WebSocket handshake.
    ///   - sending: The type used for outbound messages.
    ///   - receiving: The type used for inbound messages.
    ///   - keepalive: Optional keepalive configuration. `nil` disables automatic pings.
    /// - Returns: A ``WebSocketConnection`` backed by the session's WebSocket task.
    /// - Throws: ``SwiftNetworkingError`` if the request cannot be prepared or authentication fails.
    ///
    /// - SeeAlso: ``WebSocketConnection``, ``WebSocketKeepalive``
    public func webSocket<Incoming, Outgoing>(
        _ request: consuming some Request,
        sending: Outgoing.Type,
        receiving: Incoming.Type,
        keepalive: WebSocketKeepalive? = nil
    ) async throws(SwiftNetworkingError)
    -> WebSocketConnection<Incoming, Outgoing, Session.WebSocketTask>
    where Incoming: WebSocketIncomingMessage, Outgoing: WebSocketOutgoingMessage {

        let (prepared, _, preferences) = try Renderer().prepare(
            consume request,
            configuration: _configuration
        )
        let outgoing: PreparedRequest

        if let authentication = preferences.requestAuthentication {
            outgoing = try await authentication.authenticate(prepared)
        } else {
            outgoing = prepared
        }

        let task = session.webSocketTask(for: outgoing)
        return WebSocketConnection(
            task: task,
            sending: sending,
            receiving: receiving,
            keepalive: keepalive
        )
    }
}
