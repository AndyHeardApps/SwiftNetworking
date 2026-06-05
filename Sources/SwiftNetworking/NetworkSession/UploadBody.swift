import Foundation

/// The payload source for an upload task.
///
/// The ``data(_:)`` case holds bytes in memory while ``file(_:)`` streams from disk.
/// ``URLSessionNetworkSession`` maps these to the appropriate `URLSession` upload API.
///
/// - SeeAlso: ``Request/upload(_:)``, ``Request/upload(file:)``
public enum UploadBody: Sendable {

    // MARK: - Cases

    /// An in-memory data payload.
    case data(Data)

    /// A file on disk streamed lazily by the session.
    case file(URL)
}

/// The body of a prepared HTTP request, distinguishing between inline bodies and upload tasks.
///
/// ``inline(_:)`` is used for small bodies serialised before sending.
/// ``upload(_:)`` routes through the session's upload-task API, enabling progress reporting.
public enum RequestBody: Sendable {

    // MARK: - Cases

    /// A body serialised directly into the URL request.
    case inline(Data)

    /// A body provided via an ``UploadBody`` and handled by the session's upload task.
    case upload(UploadBody)
}

// MARK: - Custom string convertible
extension UploadBody: CustomStringConvertible {

    public var description: String {

        switch self {
        case let .data(data):
            "data(\(data.count) bytes)"
        case let .file(url):
            "file(\(url.path))"
        }
    }
}

// MARK: - Custom string convertible
extension RequestBody: CustomStringConvertible {

    public var description: String {

        switch self {
        case let .inline(data):
            "inline(\(data.count) bytes)"
        case let .upload(upload):
            "upload(\(upload))"
        }
    }
}
