import Foundation

/// A ``ResumableUploadStrategy`` that uploads each chunk using a `PUT` request with a
/// `Content-Range` header.
///
/// Use this strategy for servers that accept ranged-PUT uploads (e.g. Google Cloud Storage
/// resumable upload sessions). Supply the upload session URL obtained from the server:
///
/// ```swift
/// let strategy = RangedPutUploadStrategy(uploadSessionURL)
/// let uploader = ResumableUploader(client: client, strategy: strategy)
/// try await uploader.upload(.file(videoURL))
/// ```
///
/// - SeeAlso: ``ResumableUploader``, ``ResumableUploadStrategy``
public struct RangedPutUploadStrategy: ResumableUploadStrategy {

    // MARK: - Properties
    private let baseURL: BaseURL?
    private let headers: Headers

    // MARK: - Initializer

    /// Creates a ranged-PUT strategy.
    ///
    /// - Parameters:
    ///   - baseURL: The upload session URL. `nil` means the URL must be set via configuration.
    ///   - headers: Additional headers to include on each part request.
    public init(
        _ baseURL: BaseURL? = nil,
        headers: Headers = Headers()
    ) {

        self.baseURL = baseURL
        self.headers = headers
    }

    // MARK: - Resumable upload strategy
    public func part(for chunk: UploadChunk) -> some Request<Data> {

        let start = chunk.range.lowerBound
        let end = chunk.range.upperBound - 1
        let contentRange = "bytes \(start)-\(end)/\(chunk.totalSize)"

        return Endpoint(baseURL)
            .method(.put)
            .headers(headers.appending(key: .contentRange, value: contentRange))
            .upload(chunk.data)
    }
}
