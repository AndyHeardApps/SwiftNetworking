
/// A value for the HTTP `Connection` header.
///
/// Use ``Headers/connection(_:)-9vb0y`` to set this header on a request.
///
/// - SeeAlso: ``Headers/connection(_:)-9vb0y``
public enum ConnectionTag: String, Hashable {

    // MARK: - Cases

    /// `keep-alive` — keeps the connection open for subsequent requests.
    case keepAlive

    /// `close` — closes the connection after the response.
    case close
}

// MARK: - Custom string convertible
extension ConnectionTag: CustomStringConvertible {

    /// The raw header value string.
    public var description: String {
        rawValue
    }
}
