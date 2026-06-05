import Foundation
import SwiftNetworking

/// A pre-configured response returned by ``MockNetworkSession`` for download tasks.
///
/// Use the static factory methods — `.data(_:)`, `.file(_:)`, `.ok()`, or `.failure(_:)` —
/// and pass the result to ``MockNetworkSession/stubDownload(_:_:)``.
public struct MockDownloadResponse: Sendable {

    // MARK: - Properties

    /// The underlying outcome this response carries.
    public let result: Result<DownloadOutcome, SwiftNetworkingError>

    // MARK: - Initializer

    /// Creates a download response wrapping the given result.
    ///
    /// - Parameter result: The success outcome or failure to return when this response is consumed.
    public init(_ result: Result<DownloadOutcome, SwiftNetworkingError>) {
        self.result = result
    }
}

// MARK: - Download outcome
extension MockDownloadResponse {

    /// The physical outcome of a mock download operation.
    public enum DownloadOutcome: Sendable {

        // MARK: - Cases

        /// In-memory data that is written to a temporary file when the task executes.
        case stagedData(StatusCode, Headers, Data)

        /// An existing file URL returned directly as the download destination.
        case file(StatusCode, Headers, URL)
    }
}

// MARK: - Builders
extension MockDownloadResponse {

    /// Returns a download response that materialises `data` into a temporary file on the fly.
    ///
    /// - Parameters:
    ///   - data: The bytes to write to the temporary file.
    ///   - statusCode: The HTTP status code. Defaults to `.ok`.
    ///   - headers: Additional response headers. Defaults to empty.
    public static func data(
        _ data: Data,
        status statusCode: StatusCode = .ok,
        headers: Headers = Headers()
    ) -> MockDownloadResponse {

        MockDownloadResponse(.success(.stagedData(
            statusCode,
            headers,
            data
        )))
    }

    /// Returns a 200 OK download response with an empty body written to a temporary file.
    ///
    /// - Parameters:
    ///   - headers: Additional response headers. Defaults to empty.
    ///   - body: The bytes to write to the temporary file. Defaults to empty.
    public static func ok(
        headers: Headers = Headers(),
        body: Data = Data()
    ) -> MockDownloadResponse {

        data(
            body,
            status: .ok,
            headers: headers
        )
    }

    /// Returns a download response that points to an existing file URL.
    ///
    /// Use this when you have a fixture file on disk and want the download task to return its URL
    /// directly, without copying data into a new temporary file.
    ///
    /// - Parameters:
    ///   - url: The file URL to return as the download destination.
    ///   - statusCode: The HTTP status code. Defaults to `.ok`.
    ///   - headers: Additional response headers. Defaults to empty.
    public static func file(
        _ url: URL,
        status statusCode: StatusCode = .ok,
        headers: Headers = Headers()
    ) -> MockDownloadResponse {

        MockDownloadResponse(.success(.file(
            statusCode,
            headers,
            url
        )))
    }

    /// Returns a download response that fails with the given error.
    ///
    /// - Parameter error: The error to throw at the call site.
    public static func failure(_ error: SwiftNetworkingError) -> MockDownloadResponse {
        MockDownloadResponse(.failure(error))
    }
}

// MARK: - Materializing
extension MockDownloadResponse.DownloadOutcome {

    func response() throws(SwiftNetworkingError) -> Response<URL> {

        switch self {
        case let .stagedData(statusCode, headers, data):
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("swiftnetworking-mock-\(UUID().uuidString)")
            do {
                try data.write(to: url)
            } catch {
                throw .io(error)
            }
            return Response(
                statusCode: statusCode,
                headers: headers,
                content: url
            )

        case let .file(statusCode, headers, url):
            return Response(
                statusCode: statusCode,
                headers: headers,
                content: url
            )
        }
    }
}
