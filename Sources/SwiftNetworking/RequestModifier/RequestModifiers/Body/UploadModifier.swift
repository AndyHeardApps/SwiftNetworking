import Foundation

/// The ``RequestModifier`` that routes a request through the session's upload task.
///
/// Use ``Request/upload(_:)`` or ``Request/upload(file:)`` rather than constructing this directly.
@usableFromInline
struct _UploadModifier {

    // MARK: - Properties
    @usableFromInline let uploadBody: UploadBody

    // MARK: - Initializer
    @usableFromInline
    init(_ uploadBody: UploadBody) {
        self.uploadBody = uploadBody
    }
}

// MARK: - Custom string convertible
extension _UploadModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "UploadModifier(\(uploadBody))"
    }
}

// MARK: - Request
extension _UploadModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .upload(content.node, uploadBody)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sends the request body as an in-memory data upload task.
    ///
    /// Use this instead of ``body(_:)-83g4n`` when the session is configured for background
    /// transfers or when you need upload-progress reporting via ``TransferMonitor``. For
    /// large payloads that should not be fully loaded into memory, use ``upload(file:)`` instead.
    ///
    /// ```swift
    /// let imageData: Data = ...
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("avatar")
    ///     .method(.put)
    ///     .upload(imageData)
    /// ```
    ///
    /// - Parameter data: The raw bytes to upload.
    /// - Returns: A modified request that uses an upload task.
    ///
    /// - SeeAlso: ``upload(file:)``
    @inlinable
    public consuming func upload(_ data: Data) -> some Request<Output> {
        modifier(_UploadModifier(.data(data)))
    }

    /// Streams a file from disk as the request body using an upload task.
    ///
    /// The session reads the file lazily, making this the preferred choice for large
    /// files that would exceed available memory when loaded with ``upload(_:)``. The
    /// file must exist and be readable at the time the request is executed.
    ///
    /// ```swift
    /// let videoURL = URL(fileURLWithPath: "/tmp/export.mp4")
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("videos")
    ///     .method(.post)
    ///     .upload(file: videoURL)
    /// ```
    ///
    /// - Parameter url: A `file://` URL pointing to the payload on disk.
    /// - Returns: A modified request that streams the file as an upload task.
    ///
    /// - SeeAlso: ``upload(_:)``
    @inlinable
    public consuming func upload(file url: URL) -> some Request<Output> {
        modifier(_UploadModifier(.file(url)))
    }
}
