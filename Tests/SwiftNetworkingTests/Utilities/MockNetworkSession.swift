import Foundation
import Synchronization
@testable import SwiftNetworking

// MARK: - MockDataNetworkTask

final class MockDataNetworkTask: DataNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let result: Result<Response<Data>, SwiftNetworkingError>
    private let progressScript: [TransferProgress]
    private let holdUntilCancel: Bool

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation

    private let statusLock: Mutex<NetworkTaskStatus>
    private let hold: Mutex<CheckedContinuation<Void, Never>?>

    let progress: AsyncStream<TransferProgress>
    let status: AsyncStream<NetworkTaskStatus>

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(
        result: Result<Response<Data>, SwiftNetworkingError>,
        progressScript: [TransferProgress] = [],
        holdUntilCancel: Bool = false
    ) {

        self.result = result
        self.progressScript = progressScript
        self.holdUntilCancel = holdUntilCancel
        (progress, progressContinuation) = AsyncStream.makeStream()
        (status, statusContinuation) = AsyncStream.makeStream()
        statusLock = Mutex(.created)
        hold = Mutex(nil)
        statusContinuation.yield(.created)
    }

    // MARK: - NetworkTask
    func resume() {
        transition(to: .running)
    }

    func cancel() {

        transition(to: .cancelled)
        hold.withLock { storage in
            let continuation = storage
            storage = nil
            return continuation
        }?.resume()
        progressContinuation.finish()
        statusContinuation.finish()
    }

    // MARK: - DataNetworkTask
    func response() async throws(SwiftNetworkingError) -> Response<Data> {

        if currentStatus == .cancelled {
            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        transition(to: .running)

        for snapshot in progressScript {
            progressContinuation.yield(snapshot)
        }

        if holdUntilCancel {
            await withTaskCancellationHandler {
                await withCheckedContinuation { continuation in
                    let resumeNow = hold.withLock { storage -> Bool in
                        guard currentStatus != .cancelled, !Task.isCancelled else { return true }
                        storage = continuation
                        return false
                    }

                    if resumeNow {
                        continuation.resume()
                    }
                }
            } onCancel: {
                hold.withLock { storage in
                    let continuation = storage
                    storage = nil
                    return continuation
                }?.resume()
            }

            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        switch result {
        case let .success(response):
            transition(to: .completed)
            progressContinuation.finish()
            statusContinuation.finish()
            return response
        case let .failure(error):
            transition(to: .failed)
            progressContinuation.finish()
            statusContinuation.finish()
            throw error
        }
    }

    // MARK: - Lifecycle
    private func transition(to newStatus: NetworkTaskStatus) {

        let didChange = statusLock.withLock { current -> Bool in
            switch current {
            case .cancelled, .completed, .failed:
                return false
            default:
                guard current != newStatus else { return false }
                current = newStatus
                return true
            }
        }

        if didChange {
            statusContinuation.yield(newStatus)
        }
    }
}

// MARK: - MockUploadNetworkTask

final class MockUploadNetworkTask: UploadNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let result: Result<Response<Data>, SwiftNetworkingError>

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation
    private let statusLock: Mutex<NetworkTaskStatus>

    let progress: AsyncStream<TransferProgress>
    let status: AsyncStream<NetworkTaskStatus>

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(result: Result<Response<Data>, SwiftNetworkingError>) {

        self.result = result
        (progress, progressContinuation) = AsyncStream.makeStream()
        (status, statusContinuation) = AsyncStream.makeStream()
        statusLock = Mutex(.created)
        statusContinuation.yield(.created)
    }

    // MARK: - NetworkTask
    func resume() {
        transition(to: .running)
    }

    func cancel() {

        transition(to: .cancelled)
        progressContinuation.finish()
        statusContinuation.finish()
    }

    // MARK: - UploadNetworkTask
    func response() async throws(SwiftNetworkingError) -> Response<Data> {

        if currentStatus == .cancelled {
            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        transition(to: .running)

        switch result {
        case let .success(response):
            transition(to: .completed)
            progressContinuation.finish()
            statusContinuation.finish()
            return response
        case let .failure(error):
            transition(to: .failed)
            progressContinuation.finish()
            statusContinuation.finish()
            throw error
        }
    }

    // MARK: - Lifecycle
    private func transition(to newStatus: NetworkTaskStatus) {

        let didChange = statusLock.withLock { current -> Bool in
            switch current {
            case .cancelled, .completed, .failed:
                return false
            default:
                guard current != newStatus else { return false }
                current = newStatus
                return true
            }
        }

        if didChange {
            statusContinuation.yield(newStatus)
        }
    }
}

// MARK: - MockDownloadNetworkTask

final class MockDownloadNetworkTask: DownloadNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let result: Result<Response<URL>, SwiftNetworkingError>
    private let resumeData: Data?
    private let holdUntilCancel: Bool

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation

    private let statusLock: Mutex<NetworkTaskStatus>
    private let hold: Mutex<CheckedContinuation<Void, Never>?>

    let progress: AsyncStream<TransferProgress>
    let status: AsyncStream<NetworkTaskStatus>

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(
        result: Result<Response<URL>, SwiftNetworkingError>,
        resumeData: Data? = nil,
        holdUntilCancel: Bool = false
    ) {

        self.result = result
        self.resumeData = resumeData
        self.holdUntilCancel = holdUntilCancel
        (progress, progressContinuation) = AsyncStream.makeStream()
        (status, statusContinuation) = AsyncStream.makeStream()
        statusLock = Mutex(.created)
        hold = Mutex(nil)
        statusContinuation.yield(.created)
    }

    // MARK: - NetworkTask
    func resume() {
        transition(to: .running)
    }

    func cancel() {

        transition(to: .cancelled)
        resumeHold()
        progressContinuation.finish()
        statusContinuation.finish()
    }

    // MARK: - DownloadNetworkTask
    func response() async throws(SwiftNetworkingError) -> Response<URL> {

        if currentStatus == .cancelled {
            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        transition(to: .running)

        if holdUntilCancel {
            await withCheckedContinuation { continuation in
                let resumeNow = hold.withLock { storage -> Bool in
                    guard currentStatus != .cancelled else { return true }
                    storage = continuation
                    return false
                }

                if resumeNow {
                    continuation.resume()
                }
            }

            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        switch result {
        case let .success(response):
            transition(to: .completed)
            progressContinuation.finish()
            statusContinuation.finish()
            return response
        case let .failure(error):
            transition(to: .failed)
            progressContinuation.finish()
            statusContinuation.finish()
            throw error
        }
    }

    func cancelProducingResumeData() async -> Data? {

        transition(to: .cancelled)
        resumeHold()
        progressContinuation.finish()
        statusContinuation.finish()
        return resumeData
    }

    // MARK: - Lifecycle
    private func resumeHold() {

        hold.withLock { storage in
            let continuation = storage
            storage = nil
            return continuation
        }?.resume()
    }

    private func transition(to newStatus: NetworkTaskStatus) {

        let didChange = statusLock.withLock { current -> Bool in
            switch current {
            case .cancelled, .completed, .failed:
                return false
            default:
                guard current != newStatus else { return false }
                current = newStatus
                return true
            }
        }

        if didChange {
            statusContinuation.yield(newStatus)
        }
    }
}

// MARK: - MockWebSocketNetworkTask

final class MockWebSocketNetworkTask: WebSocketNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let lock = NSLock()

    private var incoming: [Result<WebSocketMessage, SwiftNetworkingError>]
    private let dropPongs: Bool

    private var _sentMessages: [WebSocketMessage] = []
    private var _pingCount = 0
    private var closed = false

    private var receiveHold: CheckedContinuation<Void, Never>?
    private var pingHold: CheckedContinuation<Void, Never>?

    private let statusLock: Mutex<NetworkTaskStatus>
    private let eventsContinuation: AsyncStream<WebSocketTaskEvent>.Continuation

    let events: AsyncStream<WebSocketTaskEvent>

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    var sentMessages: [WebSocketMessage] {
        lock.withLock { _sentMessages }
    }

    var pingCount: Int {
        lock.withLock { _pingCount }
    }

    // MARK: - Initializer
    init(
        incoming: [Result<WebSocketMessage, SwiftNetworkingError>] = [],
        dropPongs: Bool = false
    ) {

        self.incoming = incoming
        self.dropPongs = dropPongs
        statusLock = Mutex(.created)
        (events, eventsContinuation) = AsyncStream.makeStream()
    }

    // MARK: - Lifecycle
    func resume() {
        transition(to: .running)
    }

    func close(
        with code: WebSocketCloseCode,
        reason: Data?
    ) {

        let (heldReceive, heldPing) = lock.withLock {
            () -> (CheckedContinuation<Void, Never>?, CheckedContinuation<Void, Never>?) in
            closed = true
            let held = (receiveHold, pingHold)
            receiveHold = nil
            pingHold = nil
            return held
        }

        heldReceive?.resume()
        heldPing?.resume()
        transition(to: .cancelled)
        eventsContinuation.yield(.closed(code, reason: reason))
        eventsContinuation.finish()
    }

    // MARK: - Messaging
    func send(_ message: WebSocketMessage) async throws(SwiftNetworkingError) {
        lock.withLock { _sentMessages.append(message) }
    }

    func receive() async throws(SwiftNetworkingError) -> WebSocketMessage {

        let next: Result<WebSocketMessage, SwiftNetworkingError>? = lock.withLock {
            incoming.isEmpty ? nil : incoming.removeFirst()
        }

        if let next {
            return try next.get()
        }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let resumeNow = lock.withLock { () -> Bool in
                guard !closed else { return true }
                receiveHold = continuation
                return false
            }

            if resumeNow {
                continuation.resume()
            }
        }

        throw .transport(URLError(.cancelled))
    }

    func sendPing() async throws(SwiftNetworkingError) {

        let shouldDrop = lock.withLock { () -> Bool in
            _pingCount += 1
            return dropPongs
        }

        guard shouldDrop else {
            return
        }

        await withTaskCancellationHandler {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                let resumeNow = lock.withLock { () -> Bool in
                    guard !closed else { return true }
                    pingHold = continuation
                    return false
                }

                if resumeNow {
                    continuation.resume()
                }
            }
        } onCancel: {
            let held = lock.withLock { () -> CheckedContinuation<Void, Never>? in
                let continuation = pingHold
                pingHold = nil
                return continuation
            }

            held?.resume()
        }
    }

    // MARK: - Events
    func emit(_ event: WebSocketTaskEvent) {
        eventsContinuation.yield(event)
    }

    // MARK: - Lifecycle
    private func transition(to newStatus: NetworkTaskStatus) {

        statusLock.withLock { current in
            switch current {
            case .cancelled, .completed, .failed:
                return
            default:
                current = newStatus
            }
        }
    }
}

// MARK: - MockServerSentEventsNetworkTask

final class MockServerSentEventsNetworkTask: ServerSentEventsNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let statusLock: Mutex<NetworkTaskStatus> = Mutex(.created)

    let events: AsyncStream<ServerSentEventsTaskEvent>

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(lines: [Result<String, SwiftNetworkingError>] = []) {

        events = AsyncStream { continuation in
            for line in lines {
                switch line {
                case let .success(value):
                    continuation.yield(.line(value))
                case let .failure(error):
                    continuation.yield(.failed(error))
                    continuation.finish()
                    return
                }
            }

            continuation.yield(.completed)
            continuation.finish()
        }
    }

    // MARK: - Lifecycle
    func resume() {
        transition(to: .running)
    }

    func cancel() {
        transition(to: .cancelled)
    }

    // MARK: - Lifecycle
    private func transition(to newStatus: NetworkTaskStatus) {

        statusLock.withLock { current in
            switch current {
            case .cancelled, .completed, .failed:
                return
            default:
                current = newStatus
            }
        }
    }
}

// MARK: - MockNetworkSession

final class MockNetworkSession: NetworkSession, @unchecked Sendable {

    typealias DataTask = MockDataNetworkTask
    typealias UploadTask = MockUploadNetworkTask
    typealias DownloadTask = MockDownloadNetworkTask
    typealias WebSocketTask = MockWebSocketNetworkTask
    typealias ServerSentEventsTask = MockServerSentEventsNetworkTask

    // MARK: - State
    private let lock = NSLock()

    private var responses: [Result<Response<Data>, SwiftNetworkingError>] = []
    private var requests: [PreparedRequest] = []
    private var uploads: [UploadBody] = []
    private var progressScript: [TransferProgress] = []
    private var _holdUntilCancel = false

    private var downloadResponses: [Result<Response<URL>, SwiftNetworkingError>] = []
    private var downloadResumeData: Data?
    private var downloadHoldUntilCancel = false
    private var downloads: [PreparedRequest] = []
    private var downloadResumes: [Data] = []

    private var webSocketRequests: [PreparedRequest] = []
    private var webSocketIncoming: [Result<WebSocketMessage, SwiftNetworkingError>] = []
    private var webSocketDropPongs = false
    private var _lastWebSocketTask: MockWebSocketNetworkTask?

    private var serverSentEventsRequests: [PreparedRequest] = []
    private var serverSentEventsLines: [Result<String, SwiftNetworkingError>] = []
    private var _lastServerSentEventsTask: MockServerSentEventsNetworkTask?

    // MARK: - Inspection
    var capturedRequests: [PreparedRequest] {
        lock.withLock { requests }
    }

    var capturedUploads: [UploadBody] {
        lock.withLock { uploads }
    }

    var capturedDownloads: [PreparedRequest] {
        lock.withLock { downloads }
    }

    var capturedResumes: [Data] {
        lock.withLock { downloadResumes }
    }

    var capturedWebSocketRequests: [PreparedRequest] {
        lock.withLock { webSocketRequests }
    }

    var lastWebSocketTask: MockWebSocketNetworkTask? {
        lock.withLock { _lastWebSocketTask }
    }

    var capturedServerSentEventsRequests: [PreparedRequest] {
        lock.withLock { serverSentEventsRequests }
    }

    var lastServerSentEventsTask: MockServerSentEventsNetworkTask? {
        lock.withLock { _lastServerSentEventsTask }
    }

    // MARK: - Enqueueing
    func enqueue(_ result: Result<Response<Data>, SwiftNetworkingError>) {
        lock.withLock { responses.append(result) }
    }

    func enqueue(_ response: Response<Data>) {
        enqueue(.success(response))
    }

    func enqueue(_ error: SwiftNetworkingError) {
        enqueue(.failure(error))
    }

    func scriptProgress(_ events: [TransferProgress]) {
        lock.withLock { progressScript = events }
    }

    func holdUntilCancel() {
        lock.withLock { _holdUntilCancel = true }
    }

    func enqueueDownload(
        _ result: Result<Response<URL>, SwiftNetworkingError>,
        resumeData: Data? = nil
    ) {

        lock.withLock {
            downloadResponses.append(result)
            downloadResumeData = resumeData
        }
    }

    func enqueueDownload(
        _ response: Response<URL>,
        resumeData: Data? = nil
    ) {
        enqueueDownload(
            .success(response),
            resumeData: resumeData
        )
    }

    func enqueueDownload(
        _ error: SwiftNetworkingError,
        resumeData: Data? = nil
    ) {
        enqueueDownload(
            .failure(error),
            resumeData: resumeData
        )
    }

    func holdDownloadUntilCancel() {
        lock.withLock { downloadHoldUntilCancel = true }
    }

    func enqueueWebSocket(_ message: WebSocketMessage) {
        lock.withLock { webSocketIncoming.append(.success(message)) }
    }

    func enqueueWebSocket(_ error: SwiftNetworkingError) {
        lock.withLock { webSocketIncoming.append(.failure(error)) }
    }

    func dropWebSocketPongs() {
        lock.withLock { webSocketDropPongs = true }
    }

    func scriptServerSentEvents(_ lines: [Result<String, SwiftNetworkingError>]) {
        lock.withLock { serverSentEventsLines = lines }
    }

    func enqueueServerSentEvents(_ lines: [String]) {
        scriptServerSentEvents(lines.map { .success($0) })
    }

    // MARK: - NetworkSession
    func dataTask(for request: PreparedRequest) -> MockDataNetworkTask {

        let (result, progressScript, holdUntilCancel): (
            Result<Response<Data>, SwiftNetworkingError>, [TransferProgress], Bool
        ) = lock.withLock {

            requests.append(request)
            let result = responses.isEmpty
                ? .failure(.transport(URLError(.unknown)))
                : responses.removeFirst()
            defer {
                self.progressScript = []
                _holdUntilCancel = false
            }

            return (result, self.progressScript, _holdUntilCancel)
        }

        return MockDataNetworkTask(
            result: result,
            progressScript: progressScript,
            holdUntilCancel: holdUntilCancel
        )
    }

    func uploadTask(
        for request: PreparedRequest,
        from body: UploadBody
    ) -> MockUploadNetworkTask {

        let result: Result<Response<Data>, SwiftNetworkingError> = lock.withLock {
            requests.append(request)
            uploads.append(body)
            return responses.isEmpty
                ? .failure(.transport(URLError(.unknown)))
                : responses.removeFirst()
        }

        return MockUploadNetworkTask(result: result)
    }

    func downloadTask(for request: PreparedRequest) -> MockDownloadNetworkTask {

        let (result, resumeData, holdUntilCancel): (
            Result<Response<URL>, SwiftNetworkingError>, Data?, Bool
        ) = lock.withLock {

            requests.append(request)
            downloads.append(request)
            let result = downloadResponses.isEmpty
                ? .failure(.transport(URLError(.unknown)))
                : downloadResponses.removeFirst()
            defer { downloadHoldUntilCancel = false }
            return (result, downloadResumeData, downloadHoldUntilCancel)
        }

        return MockDownloadNetworkTask(
            result: result,
            resumeData: resumeData,
            holdUntilCancel: holdUntilCancel
        )
    }

    func webSocketTask(for request: PreparedRequest) -> MockWebSocketNetworkTask {

        let (incoming, dropPongs): ([Result<WebSocketMessage, SwiftNetworkingError>], Bool) =
            lock.withLock {
                webSocketRequests.append(request)
                defer {
                    webSocketIncoming = []
                    webSocketDropPongs = false
                }

                return (webSocketIncoming, webSocketDropPongs)
            }
        let task = MockWebSocketNetworkTask(
            incoming: incoming,
            dropPongs: dropPongs
        )
        lock.withLock { _lastWebSocketTask = task }
        return task
    }

    func serverSentEventsTask(for request: PreparedRequest) -> MockServerSentEventsNetworkTask {

        let lines: [Result<String, SwiftNetworkingError>] = lock.withLock {
            serverSentEventsRequests.append(request)
            defer { serverSentEventsLines = [] }
            return serverSentEventsLines
        }
        let task = MockServerSentEventsNetworkTask(lines: lines)
        lock.withLock { _lastServerSentEventsTask = task }
        return task
    }

    func downloadTask(resumingFrom resumeData: Data) -> MockDownloadNetworkTask {

        let (result, resume, holdUntilCancel): (
            Result<Response<URL>, SwiftNetworkingError>, Data?, Bool
        ) = lock.withLock {

            downloadResumes.append(resumeData)
            let result = downloadResponses.isEmpty
                ? .failure(.transport(URLError(.unknown)))
                : downloadResponses.removeFirst()
            defer { downloadHoldUntilCancel = false }
            return (result, downloadResumeData, downloadHoldUntilCancel)
        }

        return MockDownloadNetworkTask(
            result: result,
            resumeData: resume,
            holdUntilCancel: holdUntilCancel
        )
    }
}
