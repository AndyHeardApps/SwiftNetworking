/// A WebSocket close code as defined in RFC 6455.
///
/// Pass one of these to ``WebSocketConnection/close(with:reason:)`` when initiating a
/// graceful shutdown. The code also arrives in ``WebSocketTaskEvent/closed(_:reason:)``
/// when the server initiates the close.
///
/// - SeeAlso: ``WebSocketConnection``, ``WebSocketTaskEvent``
public enum WebSocketCloseCode: Sendable, Hashable {

    // MARK: - Cases

    /// Normal, successful closure.
    case normalClosure

    /// The endpoint is going away (e.g. server shutting down).
    case goingAway

    /// A WebSocket protocol error was encountered.
    case protocolError

    /// The received data type is unsupported by this endpoint.
    case unsupportedData

    /// The connection closed without a status code in the close frame.
    case noStatusReceived

    /// The connection closed without a close frame (e.g. a network interruption).
    case abnormalClosure

    /// A message contained data inconsistent with its type.
    case invalidFramePayloadData

    /// A message violated the connection's policy.
    case policyViolation

    /// The incoming message was too large to process.
    case messageTooBig

    /// The server requires a protocol extension that was not negotiated.
    case mandatoryExtensionMissing

    /// The server encountered an unexpected internal error.
    case internalServerError

    /// The TLS handshake failed.
    case tlsHandshakeFailure
}
