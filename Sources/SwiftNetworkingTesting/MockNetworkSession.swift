import Foundation
import SwiftNetworking

/// A `NetworkSession` implementation for use in tests.
///
/// `MockNetworkSession` records every request made through it and returns pre-configured
/// stub responses, letting you test your networking code without a live server.
///
/// Register stubs with a ``RequestMatcher`` to respond to specific requests, or use the
/// fallback queue (``enqueue(_:)``) to reply to requests in order regardless of their content.
/// When a stub sequence is exhausted, the last response in the sequence repeats.
///
/// ```swift
/// let session = MockNetworkSession()
/// let client = SessionClient(session)
///
/// session.stub(.method(.get) && .host("api.example.com"), .json(User(id: 1, name: "Alice")))
///
/// let user = try await client.send(GetUser(id: 1))
/// session.expectRequest(.method(.get))
/// ```
///
/// - Note: Pass `strict: true` to `init` to make any unmatched request throw ``UnmatchedRequest``
///   rather than returning an empty response. Useful for catching unexpected network calls in tests.
public final class MockNetworkSession: NetworkSession, @unchecked Sendable {

    public typealias DataTask = MockDataNetworkTask
    public typealias UploadTask = MockUploadNetworkTask
    public typealias DownloadTask = MockDownloadNetworkTask
    public typealias WebSocketTask = MockWebSocketNetworkTask
    public typealias ServerSentEventsTask = MockServerSentEventsNetworkTask

    // MARK: - Properties
    private let lock = NSLock()
    private let strict: Bool

    private var dataStubs: [Stub<MockResponse>] = []
    private var dataFallback: [MockResponse] = []

    private var downloadStubs: [Stub<MockDownloadResponse>] = []
    private var downloadFallback: [MockDownloadResponse] = []

    private var webSocketStubs: [Stub<MockWebSocketScript>] = []
    private var webSocketFallback: [MockWebSocketScript] = []

    private var serverSentEventsStubs: [Stub<MockServerSentEventsScript>] = []
    private var serverSentEventsFallback: [MockServerSentEventsScript] = []

    private var _recordedRequests: [RecordedRequest] = []
    private var _lastWebSocketTask: MockWebSocketNetworkTask?
    private var _lastServerSentEventsTask: MockServerSentEventsNetworkTask?

    // MARK: - Initializer

    /// Creates a new mock session.
    ///
    /// - Parameter strict: When `true`, any request that has no matching stub or fallback
    ///   response causes a ``SwiftNetworkingError/transport(_:)`` wrapping ``UnmatchedRequest``
    ///   rather than returning an empty success. Use this to catch unexpected network calls.
    public init(strict: Bool = false) {
        self.strict = strict
    }

    // MARK: - Inspection

    /// All requests made through this session, in the order they were received, including the
    /// transport channel and upload body for each.
    public var recordedRequests: [RecordedRequest] {
        lock.withLock { _recordedRequests }
    }

    /// The ``PreparedRequest`` for every request made through this session, in order.
    public var requests: [PreparedRequest] {
        lock.withLock { _recordedRequests.map(\.request) }
    }

    /// The upload bodies from all upload-channel requests, in order.
    public var uploadBodies: [UploadBody] {
        lock.withLock { _recordedRequests.compactMap(\.uploadBody) }
    }

    /// The most recently created WebSocket task. Set after each call to `webSocketTask(for:)`.
    public var lastWebSocketTask: MockWebSocketNetworkTask? {
        lock.withLock { _lastWebSocketTask }
    }

    /// The most recently created server-sent events task. Set after each call to `serverSentEventsTask(for:)`.
    public var lastServerSentEventsTask: MockServerSentEventsNetworkTask? {
        lock.withLock { _lastServerSentEventsTask }
    }

    /// All recorded requests that satisfy the given matcher.
    ///
    /// - Parameter matcher: The ``RequestMatcher`` to filter by.
    /// - Returns: Every ``PreparedRequest`` that the matcher accepted.
    public func requests(matching matcher: RequestMatcher) -> [PreparedRequest] {
        requests.filter { matcher.matches($0) }
    }
}

// MARK: - Recorded request
extension MockNetworkSession {

    /// A single recorded network interaction.
    public struct RecordedRequest: Sendable {

        // MARK: - Channel

        /// The transport channel used for a recorded request.
        public enum Channel: Sendable {

            // MARK: - Cases

            /// A standard data task.
            case data
            /// An upload task.
            case upload
            /// A download task.
            case download
            /// A WebSocket task.
            case webSocket
            /// A server-sent events task.
            case serverSentEvents
        }

        // MARK: - Properties

        /// The prepared request that was executed.
        public let request: PreparedRequest

        /// The transport channel through which the request was sent.
        public let channel: Channel

        /// The upload body, if the request was sent via the upload channel.
        public let uploadBody: UploadBody?
    }
}

// MARK: - Data registration
extension MockNetworkSession {

    /// Registers a sequence of data responses for requests that satisfy the given matcher.
    ///
    /// Responses are consumed in order. When the sequence is exhausted, the last response
    /// repeats for all subsequent matching requests.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive these responses.
    ///   - responses: The ordered list of responses to return.
    public func stub(
        _ matcher: RequestMatcher,
        responses: [MockResponse]
    ) {
        lock.withLock { dataStubs.append(Stub(matcher: matcher, responses: responses)) }
    }

    /// Registers a single data response for requests that satisfy the given matcher.
    ///
    /// The response repeats for all subsequent matching requests.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive this response.
    ///   - response: The response to return.
    public func stub(
        _ matcher: RequestMatcher,
        _ response: MockResponse
    ) {
        stub(matcher, responses: [response])
    }

    /// Adds a data response to the fallback queue.
    ///
    /// Fallback responses are consumed in FIFO order and apply to any data request that has
    /// no matching stub. Use ``stub(_:_:)`` when you want to scope a response to specific requests.
    ///
    /// - Parameter response: The response to enqueue.
    public func enqueue(_ response: MockResponse) {
        lock.withLock { dataFallback.append(response) }
    }
}

// MARK: - Download registration
extension MockNetworkSession {

    /// Registers a sequence of download responses for requests that satisfy the given matcher.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive these responses.
    ///   - responses: The ordered list of ``MockDownloadResponse`` values to return.
    public func stubDownload(
        _ matcher: RequestMatcher,
        responses: [MockDownloadResponse]
    ) {
        lock.withLock { downloadStubs.append(Stub(matcher: matcher, responses: responses)) }
    }

    /// Registers a single download response for requests that satisfy the given matcher.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive this response.
    ///   - response: The ``MockDownloadResponse`` to return.
    public func stubDownload(
        _ matcher: RequestMatcher,
        _ response: MockDownloadResponse
    ) {
        stubDownload(matcher, responses: [response])
    }

    /// Adds a download response to the fallback queue.
    ///
    /// - Parameter response: The ``MockDownloadResponse`` to enqueue.
    public func enqueueDownload(_ response: MockDownloadResponse) {
        lock.withLock { downloadFallback.append(response) }
    }
}

// MARK: - WebSocket registration
extension MockNetworkSession {

    /// Registers a sequence of WebSocket scripts for requests that satisfy the given matcher.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive these scripts.
    ///   - scripts: The ordered list of ``MockWebSocketScript`` values to apply.
    public func stubWebSocket(
        _ matcher: RequestMatcher,
        scripts: [MockWebSocketScript]
    ) {
        lock.withLock { webSocketStubs.append(Stub(matcher: matcher, responses: scripts)) }
    }

    /// Registers a single WebSocket script for requests that satisfy the given matcher.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive this script.
    ///   - script: The ``MockWebSocketScript`` to apply.
    public func stubWebSocket(
        _ matcher: RequestMatcher,
        _ script: MockWebSocketScript
    ) {
        stubWebSocket(matcher, scripts: [script])
    }

    /// Adds a WebSocket script to the fallback queue.
    ///
    /// - Parameter script: The ``MockWebSocketScript`` to enqueue.
    public func enqueueWebSocket(_ script: MockWebSocketScript) {
        lock.withLock { webSocketFallback.append(script) }
    }
}

// MARK: - Server-sent events registration
extension MockNetworkSession {

    /// Registers a sequence of SSE scripts for requests that satisfy the given matcher.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive these scripts.
    ///   - scripts: The ordered list of ``MockServerSentEventsScript`` values to apply.
    public func stubServerSentEvents(
        _ matcher: RequestMatcher,
        scripts: [MockServerSentEventsScript]
    ) {
        lock.withLock { serverSentEventsStubs.append(Stub(matcher: matcher, responses: scripts)) }
    }

    /// Registers a single SSE script for requests that satisfy the given matcher.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` that selects which requests receive this script.
    ///   - script: The ``MockServerSentEventsScript`` to apply.
    public func stubServerSentEvents(
        _ matcher: RequestMatcher,
        _ script: MockServerSentEventsScript
    ) {
        stubServerSentEvents(matcher, scripts: [script])
    }

    /// Adds an SSE script to the fallback queue.
    ///
    /// - Parameter script: The ``MockServerSentEventsScript`` to enqueue.
    public func enqueueServerSentEvents(_ script: MockServerSentEventsScript) {
        lock.withLock { serverSentEventsFallback.append(script) }
    }
}

// MARK: - NetworkSession
extension MockNetworkSession {

    public func dataTask(for request: PreparedRequest) -> MockDataNetworkTask {

        let result: Result<Response<Data>, SwiftNetworkingError> = lock.withLock {
            record(request, channel: .data, uploadBody: nil)
            return dataResult(for: request)
        }

        return MockDataNetworkTask(result: result)
    }

    public func uploadTask(
        for request: PreparedRequest,
        from body: UploadBody
    ) -> MockUploadNetworkTask {

        let result: Result<Response<Data>, SwiftNetworkingError> = lock.withLock {
            record(request, channel: .upload, uploadBody: body)
            return dataResult(for: request)
        }

        return MockUploadNetworkTask(result: result)
    }

    public func downloadTask(for request: PreparedRequest) -> MockDownloadNetworkTask {

        let result: Result<Response<URL>, SwiftNetworkingError> = lock.withLock {
            record(request, channel: .download, uploadBody: nil)
            return downloadResult(for: request)
        }

        return MockDownloadNetworkTask(result: result)
    }

    public func webSocketTask(for request: PreparedRequest) -> MockWebSocketNetworkTask {

        let script: MockWebSocketScript = lock.withLock {
            record(request, channel: .webSocket, uploadBody: nil)
            return resolve(request, stubs: &webSocketStubs, fallback: &webSocketFallback)
                ?? MockWebSocketScript()
        }

        let task = MockWebSocketNetworkTask(
            incoming: script.incoming,
            dropPongs: script.dropPongs
        )
        lock.withLock { _lastWebSocketTask = task }
        return task
    }

    public func serverSentEventsTask(for request: PreparedRequest) -> MockServerSentEventsNetworkTask {

        let script: MockServerSentEventsScript = lock.withLock {
            record(request, channel: .serverSentEvents, uploadBody: nil)
            return resolve(request, stubs: &serverSentEventsStubs, fallback: &serverSentEventsFallback)
                ?? MockServerSentEventsScript(lines: [])
        }

        let task = MockServerSentEventsNetworkTask(lines: script.lines)
        lock.withLock { _lastServerSentEventsTask = task }
        return task
    }
}

// MARK: - Resolution
extension MockNetworkSession {

    private func record(
        _ request: PreparedRequest,
        channel: RecordedRequest.Channel,
        uploadBody: UploadBody?
    ) {

        _recordedRequests.append(RecordedRequest(
            request: request,
            channel: channel,
            uploadBody: uploadBody
        ))
    }

    private func resolve<Payload>(
        _ request: PreparedRequest,
        stubs: inout [Stub<Payload>],
        fallback: inout [Payload]
    ) -> Payload? {

        for index in stubs.indices {
            guard stubs[index].matches(request), !stubs[index].isExhausted else {
                continue
            }
            return stubs[index].next()
        }

        guard !strict, !fallback.isEmpty else {
            return nil
        }
        return fallback.removeFirst()
    }

    private func dataResult(for request: PreparedRequest) -> Result<Response<Data>, SwiftNetworkingError> {

        guard let response = resolve(request, stubs: &dataStubs, fallback: &dataFallback) else {
            return .failure(.transport(UnmatchedRequest(request: request, channel: .data)))
        }
        return response.result
    }

    private func downloadResult(for request: PreparedRequest) -> Result<Response<URL>, SwiftNetworkingError> {

        guard let response = resolve(request, stubs: &downloadStubs, fallback: &downloadFallback) else {
            return .failure(.transport(UnmatchedRequest(request: request, channel: .download)))
        }

        switch response.result {
        case let .success(outcome):
            do {
                return .success(try outcome.response())
            } catch {
                return .failure(error)
            }
        case let .failure(error):
            return .failure(error)
        }
    }
}

// MARK: - Unmatched request
extension MockNetworkSession {

    /// Error thrown when `strict` mode is enabled and a request has no matching stub.
    public struct UnmatchedRequest: Error, CustomStringConvertible {

        // MARK: - Properties

        /// The request that had no matching stub.
        public let request: PreparedRequest

        /// The transport channel through which the unmatched request arrived.
        public let channel: RecordedRequest.Channel

        // MARK: - Custom string convertible
        public var description: String {
            "MockNetworkSession had no stubbed response for \(channel) request:\n\(request)"
        }
    }
}
