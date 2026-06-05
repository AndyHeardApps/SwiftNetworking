/// Splits a large payload into chunks and uploads them using a ``ResumableUploadStrategy``.
///
/// `ResumableUploader` handles chunking, concurrency, and progress reporting. Pass a
/// strategy that knows how to upload each individual part:
///
/// ```swift
/// let uploader = ResumableUploader(
///     client: client,
///     strategy: RangedPutUploadStrategy(#url("https://upload.example.com"))
/// )
///
/// Task {
///     for await progress in uploader.progress {
///         print("\(Int(progress.fractionCompleted * 100))%")
///     }
/// }
///
/// let result = try await uploader.upload(.file(videoURL))
/// ```
///
/// To resume an interrupted upload, pass previously collected ``UploadPartReceipt`` values
/// to the `resuming` parameter of ``upload(_:resuming:)``.
///
/// - SeeAlso: ``ResumableUploadStrategy``, ``ChunkedUploadConfiguration``, ``RangedPutUploadStrategy``
public struct ResumableUploader<C: Client, Strategy: ResumableUploadStrategy>: Sendable {

    // MARK: - Properties
    private let client: C
    private let strategy: Strategy
    private let configuration: ChunkedUploadConfiguration
    private let progressBroadcaster: Broadcaster<TransferProgress> = Broadcaster()

    /// An async stream of upload progress snapshots.
    ///
    /// Subscribe before calling ``upload(_:resuming:)`` to receive progress updates.
    /// The stream finishes when the upload completes or fails.
    public nonisolated var progress: AsyncStream<TransferProgress> {
        progressBroadcaster.subscribe()
    }

    // MARK: - Initializer

    /// Creates a resumable uploader.
    ///
    /// - Parameters:
    ///   - client: The client used to send individual part requests.
    ///   - strategy: The strategy that produces part requests and receipts.
    ///   - configuration: Chunk size and concurrency settings. Defaults to 5 MiB chunks, serial upload.
    public init(
        client: C,
        strategy: Strategy,
        configuration: ChunkedUploadConfiguration = ChunkedUploadConfiguration()
    ) {

        self.client = client
        self.strategy = strategy
        self.configuration = configuration
    }

    // MARK: - Uploading

    /// Splits `source` into chunks and uploads each one using the strategy.
    ///
    /// Parts listed in `resumed` (or returned by the strategy's `existingReceipts()`) are
    /// skipped — only the remaining parts are uploaded. The strategy's `finalize(_:)` is
    /// called after all parts are complete if it returns a non-`nil` request.
    ///
    /// - Parameters:
    ///   - source: The data source to upload.
    ///   - resumed: Part receipts from a previous interrupted upload. Defaults to `[]`.
    /// - Returns: A ``ResumableUploadResult`` with all receipts and the optional finalization response.
    /// - Throws: ``SwiftNetworkingError`` if any part upload or the finalization request fails.
    public func upload(
        _ source: UploadSource,
        resuming resumed: [UploadPartReceipt] = []
    ) async throws(SwiftNetworkingError) -> ResumableUploadResult<Strategy.FinalizeRequest.Output> {

        defer {
            progressBroadcaster.finish()
        }

        try await strategy.start()

        let totalSize = try source.totalSize()
        let specs = Self.chunkSpecs(
            totalSize: totalSize,
            chunkSize: configuration.chunkSize
        )
        let lengthByIndex = Dictionary(
            uniqueKeysWithValues: specs.map { ($0.index, $0.range.upperBound - $0.range.lowerBound) }
        )

        var receiptsByIndex: [Int: UploadPartReceipt] = [:]
        for receipt in resumed {
            receiptsByIndex[receipt.index] = receipt
        }
        for receipt in try await strategy.existingReceipts() {
            receiptsByIndex[receipt.index] = receipt
        }

        let completedIndices = Set(receiptsByIndex.keys)
        let remaining = specs.filter { !completedIndices.contains($0.index) }

        var cumulativeBytes = completedIndices.reduce(into: Int64(0)) { partial, index in
            partial += lengthByIndex[index] ?? 0
        }

        if cumulativeBytes > 0 {
            progressBroadcaster.yield(
                TransferProgress(
                    bytesSent: cumulativeBytes,
                    totalBytesToSend: totalSize
                )
            )
        }

        let limit = max(1, configuration.maxConcurrentParts)

        do {
            try await withThrowingTaskGroup(of: UploadPartReceipt.self) { group in

                var iterator = remaining.makeIterator()
                var inFlight = 0

                while inFlight < limit, let spec = iterator.next() {
                    group.addTask {
                        try await self.process(
                            spec,
                            from: source,
                            totalSize: totalSize
                        )
                    }
                    inFlight += 1
                }

                while let receipt = try await group.next() {
                    inFlight -= 1
                    receiptsByIndex[receipt.index] = receipt
                    cumulativeBytes += lengthByIndex[receipt.index] ?? 0
                    progressBroadcaster.yield(
                        TransferProgress(
                            bytesSent: cumulativeBytes,
                            totalBytesToSend: totalSize
                        )
                    )

                    if let spec = iterator.next() {
                        group.addTask {
                            try await self.process(
                                spec,
                                from: source,
                                totalSize: totalSize
                            )
                        }
                        inFlight += 1
                    }
                }
            }
        } catch let error as SwiftNetworkingError {
            throw error
        } catch {
            throw .unknown(error)
        }

        let receipts = receiptsByIndex.values.sorted { $0.index < $1.index }

        guard let request = strategy.finalize(receipts) else {
            return ResumableUploadResult(
                receipts: receipts,
                finalResponse: nil
            )
        }

        return ResumableUploadResult(
            receipts: receipts,
            finalResponse: try await client.send(request)
        )
    }
}

// MARK: - Part processing
private extension ResumableUploader {

    func process(
        _ spec: ChunkSpec,
        from source: UploadSource,
        totalSize: Int64
    ) async throws(SwiftNetworkingError) -> UploadPartReceipt {

        let data = try source.read(spec.range)
        let chunk = UploadChunk(
            index: spec.index,
            range: spec.range,
            totalSize: totalSize,
            data: data
        )
        let response = try await client.send(strategy.part(for: chunk))

        return strategy.receipt(
            from: response,
            chunk: chunk
        )
    }
}

// MARK: - Chunk specification
private extension ResumableUploader {

    struct ChunkSpec: Sendable {

        // MARK: Properties
        let index: Int
        let range: Range<Int64>
    }

    static func chunkSpecs(
        totalSize: Int64,
        chunkSize: Int64
    ) -> [ChunkSpec] {

        guard totalSize > 0 else {
            return []
        }

        let size = max(1, chunkSize)
        var specs: [ChunkSpec] = []
        var start: Int64 = 0
        var index = 0

        while start < totalSize {
            let end = min(start + size, totalSize)
            specs.append(
                ChunkSpec(
                    index: index,
                    range: start..<end
                )
            )
            start = end
            index += 1
        }

        return specs
    }
}
