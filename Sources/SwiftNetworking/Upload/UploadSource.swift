import Foundation

/// The source of bytes for a resumable multi-part upload.
///
/// Pass an `UploadSource` to ``ResumableUploader/upload(_:resuming:)`` to specify whether
/// the upload data lives in memory or on disk. The `.file` case reads data lazily in
/// chunks, making it suitable for large files.
///
/// - SeeAlso: ``ResumableUploader``
public enum UploadSource: Sendable {

    // MARK: - Cases

    /// An in-memory data payload.
    case data(Data)

    /// A file on disk read lazily in chunks during the upload.
    case file(URL)
}

// MARK: - Reading
extension UploadSource {

    /// Returns the total number of bytes in the source.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the file's size cannot be determined.
    public func totalSize() throws(SwiftNetworkingError) -> Int64 {

        switch self {
        case let .data(data):
            return Int64(data.count)

        case let .file(url):
            do {
                let values = try url.resourceValues(forKeys: [.fileSizeKey])

                guard let size = values.fileSize else {
                    throw SwiftNetworkingError.io(URLError(.zeroByteResource))
                }

                return Int64(size)
            } catch let error as SwiftNetworkingError {
                throw error
            } catch {
                throw .io(error)
            }
        }
    }

    /// Reads the bytes in `range` from the source.
    ///
    /// - Parameter range: The byte range to read.
    /// - Returns: The bytes in the specified range.
    /// - Throws: ``SwiftNetworkingError`` if the file cannot be read.
    public func read(_ range: Range<Int64>) throws(SwiftNetworkingError) -> Data {

        switch self {
        case let .data(data):
            let lowerBound = data.startIndex + Int(range.lowerBound)
            let upperBound = data.startIndex + Int(range.upperBound)
            return data.subdata(in: lowerBound..<upperBound)

        case let .file(url):
            do {
                let handle = try FileHandle(forReadingFrom: url)
                defer { try? handle.close() }

                try handle.seek(toOffset: UInt64(range.lowerBound))
                let length = Int(range.upperBound - range.lowerBound)
                return try handle.read(upToCount: length) ?? Data()
            } catch {
                throw .io(error)
            }
        }
    }
}
