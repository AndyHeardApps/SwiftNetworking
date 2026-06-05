import Foundation

/// The primary execution interface for sending HTTP requests.
///
/// Implement `Client` to provide a custom transport, or use the built-in ``SessionClient``
/// backed by a ``NetworkSession``. Build a configured client by chaining DSL modifiers:
///
/// ```swift
/// let client = SessionClient(URLSessionNetworkSession())
///     .baseURL(#url("https://api.example.com"))
///     .timeout(.seconds(30))
/// ```
///
/// Use ``send(_:)`` for simple async/await, or ``task(_:)`` when you need progress reporting
/// or cancellation:
///
/// ```swift
/// // Simple send — await the decoded response directly
/// let response = try await client.send(
///     Endpoint()
///         .path {
///             "users"
///             userID
///         }
///         .decode(User.self)
/// )
///
/// // Task — observe progress and cancel independently
/// let operation = client.task(
///     Endpoint()
///         .path("avatar")
///         .decode(Data.self)
/// )
/// for await progress in operation.progress {
///     print(progress.fractionCompleted)
/// }
/// let response = try await operation.value
/// ```
///
/// - SeeAlso: ``SessionClient``, ``AnyClient``, ``ClientModifier``
public protocol Client: Sendable {

    // MARK: - Functions
    func _execute(_ request: PreparedRequest) async throws(SwiftNetworkingError) -> Response<Data>
    func _executeDownload(_ request: PreparedRequest) async throws(SwiftNetworkingError) -> Response<URL>

    // MARK: - Properties
    var _configuration: ConfigurationValues { get }
}

// MARK: - Default configuration
extension Client {

    public var _configuration: ConfigurationValues {
        ConfigurationValues()
    }
}

// MARK: - Default download
extension Client {

    public func _executeDownload(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<URL> {
        throw .unsupportedOperation("this client does not support downloads")
    }
}

// MARK: - Sending
extension Client {

    /// Sends a request and returns the decoded response.
    ///
    /// The call suspends until the response arrives and the response decoder is applied.
    /// Prefer ``task(_:)`` when you need upload/download progress or independent cancellation.
    ///
    /// ```swift
    /// let response = try await client.send(
    ///     Endpoint()
    ///         .baseURL(#url("https://api.example.com"))
    ///         .path {
    ///             "users"
    ///             userID
    ///         }
    ///         .decode(User.self)
    /// )
    /// let user = response.content
    /// ```
    ///
    /// - Parameter request: The request to execute.
    /// - Returns: The decoded response including status code and headers.
    /// - Throws: ``SwiftNetworkingError`` on network failure, status assertion failure, or decoding failure.
    ///
    /// - SeeAlso: ``task(_:)``
    public func send<R: Request>(
        _ request: consuming R
    ) async throws(SwiftNetworkingError) -> Response<R.Output> {

        let (prepared, decoder, preferences) = try Renderer().prepare(
            consume request,
            configuration: _configuration
        )
        return try decoder.modify(
            try await _run(
                prepared,
                preferences
            )
        )
    }

    /// Creates a ``NetworkOperation`` for a request with progress and cancellation support.
    ///
    /// The operation begins executing immediately. Use this instead of ``send(_:)`` when you
    /// need to report progress to the UI or cancel the request before it completes:
    ///
    /// ```swift
    /// let operation = client.task(
    ///     Endpoint()
    ///         .baseURL(#url("https://api.example.com"))
    ///         .path("file")
    ///         .upload(imageData)
    ///         .decodeVoid()
    /// )
    /// for await progress in operation.progress {
    ///     uploadProgress = progress.fractionCompleted
    /// }
    /// try await operation.value
    /// ```
    ///
    /// - Parameter request: The request to execute.
    /// - Returns: A ``NetworkOperation`` that is already executing.
    ///
    /// - SeeAlso: ``send(_:)``, ``NetworkOperation``
    public func task<R: Request>(
        _ request: consuming R
    ) -> NetworkOperation<R.Output> {

        let monitor = TransferMonitor()

        let prepared: PreparedRequest
        let decoder: R.Decoder
        let preferences: PreferenceValues

        do {
            (prepared, decoder, preferences) = try Renderer().prepare(
                consume request,
                configuration: _configuration
            )
        } catch {
            monitor.finish()
            return NetworkOperation(
                progress: monitor.progress,
                status: monitor.status,
                work: Task { .failure(error) },
                decode: { (_) throws(SwiftNetworkingError) in
                    throw error
                },
                monitor: monitor
            )
        }

        let work = Task<Result<Response<Data>, SwiftNetworkingError>, Never> {
            let result = await TransferMonitorStorage.withValue(monitor) {
                () async -> Result<Response<Data>, SwiftNetworkingError> in

                do throws(SwiftNetworkingError) {
                    return .success(try await _run(
                        prepared,
                        preferences
                    ))
                } catch {
                    return .failure(error)
                }
            }

            await monitor.finishDraining()
            return result
        }

        return NetworkOperation(
            progress: monitor.progress,
            status: monitor.status,
            work: work,
            decode: { (raw) throws(SwiftNetworkingError) in
                try decoder.modify(raw)
            },
            monitor: monitor
        )
    }

    private func _run(
        _ prepared: PreparedRequest,
        _ preferences: PreferenceValues
    ) async throws(SwiftNetworkingError) -> Response<Data> {

        let outgoing: PreparedRequest

        if let authentication = preferences.requestAuthentication {
            outgoing = try await authentication.authenticate(prepared)
        } else {
            outgoing = prepared
        }

        var rawResponse = try await _execute(outgoing)

        if
            rawResponse.statusCode == .unauthorized,
            let authentication = preferences.requestAuthentication
        {
            let reauthenticated = try await authentication.reauthenticate(prepared)
            rawResponse = try await _execute(reauthenticated)
        }

        if let serverError = _configuration.mapErrorResponse(rawResponse) {
            throw serverError
        }

        return rawResponse
    }
}

// MARK: - Downloading
extension Client {

    /// Downloads a resource to a temporary file, processes it with a closure, then deletes the file.
    ///
    /// The downloaded file lives only for the duration of `perform`. This overload is useful
    /// when you need to parse, copy, or otherwise handle the file without keeping it permanently:
    ///
    /// ```swift
    /// let image = try await client.download(imageRequest) { url in
    ///     try UIImage(data: Data(contentsOf: url))
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - request: The request to execute as a download task.
    ///   - perform: A closure that receives the temporary file URL and returns a value. The
    ///     file is deleted automatically once the closure returns.
    /// - Returns: The value produced by `perform`.
    /// - Throws: Any error thrown by the download or by `perform`.
    ///
    /// - SeeAlso: ``download(_:to:)``, ``downloadTask(_:to:)``
    public func download<R: Request, Output>(
        _ request: consuming R,
        perform: (URL) async throws -> Output
    ) async throws -> Output {

        let (prepared, _, preferences) = try Renderer().prepare(
            consume request,
            configuration: _configuration
        )
        let response = try await _runDownload(
            prepared,
            preferences,
            to: nil
        )
        let staged = response.content
        defer { try? FileManager.default.removeItem(at: staged) }
        return try await perform(staged)
    }

    /// Downloads a resource and moves the file to a specified destination URL.
    ///
    /// Any existing file at `destination` is removed before the move. Prefer this overload when
    /// you want to persist the download. For temporary processing use ``download(_:perform:)``
    /// instead, or use ``downloadTask(_:to:)`` for progress reporting.
    ///
    /// ```swift
    /// let cacheURL = FileManager.default.temporaryDirectory.appendingPathComponent("avatar.jpg")
    /// let response = try await client.download(avatarRequest, to: cacheURL)
    /// ```
    ///
    /// - Parameters:
    ///   - request: The request to execute as a download task.
    ///   - destination: The file URL to move the downloaded content to.
    /// - Returns: A ``Response`` whose content is the final `destination` URL.
    /// - Throws: ``SwiftNetworkingError`` on failure.
    ///
    /// - SeeAlso: ``download(_:perform:)``, ``downloadTask(_:to:)``
    public func download<R: Request>(
        _ request: consuming R,
        to destination: URL
    ) async throws(SwiftNetworkingError) -> Response<URL> {

        let (prepared, _, preferences) = try Renderer().prepare(
            consume request,
            configuration: _configuration
        )
        return try await _runDownload(
            prepared,
            preferences,
            to: destination
        )
    }

    /// Creates a ``DownloadOperation`` with progress and cancellation support.
    ///
    /// Use this instead of ``download(_:to:)`` when you need to show download progress
    /// or support cancellation with resume data:
    ///
    /// ```swift
    /// let operation = client.downloadTask(videoRequest, to: destinationURL)
    /// for await progress in operation.progress {
    ///     downloadProgress = progress.fractionCompleted
    /// }
    /// let response = try await operation.value
    /// ```
    ///
    /// If the user cancels, call ``DownloadOperation/cancelProducingResumeData()`` to obtain
    /// data for resuming later.
    ///
    /// - Parameters:
    ///   - request: The request to execute as a download task.
    ///   - destination: The file URL to move the downloaded content to.
    /// - Returns: A ``DownloadOperation`` that is already executing.
    ///
    /// - SeeAlso: ``download(_:to:)``, ``DownloadOperation``
    public func downloadTask<R: Request>(
        _ request: consuming R,
        to destination: URL
    ) -> DownloadOperation {

        let monitor = TransferMonitor()

        let prepared: PreparedRequest
        let preferences: PreferenceValues

        do {
            (prepared, _, preferences) = try Renderer().prepare(
                consume request,
                configuration: _configuration
            )
        } catch {
            monitor.finish()
            return DownloadOperation(
                progress: monitor.progress,
                status: monitor.status,
                work: Task { .failure(error) },
                monitor: monitor
            )
        }

        let work = Task<Result<Response<URL>, SwiftNetworkingError>, Never> {
            let result = await TransferMonitorStorage.withValue(monitor) {
                () async -> Result<Response<URL>, SwiftNetworkingError> in

                do throws(SwiftNetworkingError) {
                    return .success(try await _runDownload(
                        prepared,
                        preferences,
                        to: destination
                    ))
                } catch {
                    return .failure(error)
                }
            }

            await monitor.finishDraining()
            return result
        }

        return DownloadOperation(
            progress: monitor.progress,
            status: monitor.status,
            work: work,
            monitor: monitor
        )
    }

    private func _runDownload(
        _ prepared: PreparedRequest,
        _ preferences: PreferenceValues,
        to destination: URL?
    ) async throws(SwiftNetworkingError) -> Response<URL> {

        if case .upload? = prepared.body {
            throw .unsupportedOperation("a download cannot be performed with an upload body")
        }

        let outgoing: PreparedRequest

        if let authentication = preferences.requestAuthentication {
            outgoing = try await authentication.authenticate(prepared)
        } else {
            outgoing = prepared
        }

        var rawResponse = try await _executeDownload(outgoing)

        if
            rawResponse.statusCode == .unauthorized,
            let authentication = preferences.requestAuthentication
        {
            let reauthenticated = try await authentication.reauthenticate(prepared)
            try? FileManager.default.removeItem(at: rawResponse.content)
            rawResponse = try await _executeDownload(reauthenticated)
        }

        if
            !rawResponse.statusCode.isSuccess,
            _configuration.errorDecoder != nil
        {
            let data = (try? Data(contentsOf: rawResponse.content)) ?? Data()
            let probe = Response(
                statusCode: rawResponse.statusCode,
                headers: rawResponse.headers,
                content: data
            )

            if let serverError = _configuration.mapErrorResponse(probe) {
                try? FileManager.default.removeItem(at: rawResponse.content)
                throw serverError
            }
        }

        guard let destination else {
            return rawResponse
        }

        try? FileManager.default.removeItem(at: destination)

        do {
            try FileManager.default.moveItem(
                at: rawResponse.content,
                to: destination
            )
        } catch {
            throw .io(error)
        }

        return rawResponse.map { _ in
            destination
        }
    }
}
