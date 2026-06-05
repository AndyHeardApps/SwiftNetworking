# Resumable Uploads

[← Back to README](../README.md)

`ResumableUploader` splits a large file into chunks and uploads them using any strategy you provide. It handles concurrency, progress reporting, and resume-after-interruption.

---

## Quick start with ranged PUT

`RangedPutUploadStrategy` implements the common `Content-Range` PUT pattern used by Google Cloud Storage resumable sessions and similar APIs.

```swift
// Obtain an upload session URL from the server first, then:
let strategy = RangedPutUploadStrategy(uploadSessionURL)
let uploader = ResumableUploader(client: client, strategy: strategy)

let result = try await uploader.upload(.file(videoURL))
print("Uploaded \(result.receipts.count) parts")
```

---

## Progress reporting

Subscribe to `progress` before calling `upload(_:)`:

```swift
Task {
    for await progress in uploader.progress {
        print("\(Int(progress.fractionCompleted * 100))%")
    }
}

let result = try await uploader.upload(.file(videoURL))
```

---

## Resuming an interrupted upload

Persist receipts between sessions to resume without re-uploading completed parts:

```swift
// First attempt
let result = try await uploader.upload(.file(videoURL))
let savedReceipts = result.receipts   // persist these

// Later, resume from where it left off
let result = try await uploader.upload(.file(videoURL), resuming: savedReceipts)
```

---

## Custom strategy

Implement `ResumableUploadStrategy` to support any multi-part upload API (e.g. AWS S3 Multipart):

```swift
struct S3MultipartStrategy: ResumableUploadStrategy {
    let uploadID: String
    let bucket: String
    let key: String

    func part(for chunk: UploadChunk) -> some Request<Data> {
        Endpoint()
            .baseURL(#url("https://s3.amazonaws.com"))
            .method(.put)
            .path {
                bucket
                key
            }
            .query {
                Query.Item.int(key: "partNumber", value: chunk.index + 1)
                Query.Item.string(key: "uploadId", value: uploadID)
            }
            .upload(chunk.data)
    }

    func finalize(_ receipts: [UploadPartReceipt]) -> (some Request<CompleteUploadResponse>)? {
        Endpoint()
            .baseURL(#url("https://s3.amazonaws.com"))
            .method(.post)
            .path {
                bucket
                key
            }
            .query(["uploadId": uploadID])
            .decode(CompleteUploadResponse.self)
    }
}
```

---

## Configuration

```swift
let config = ChunkedUploadConfiguration(
    chunkSize: 10 * 1024 * 1024,   // 10 MiB chunks
    maxConcurrentParts: 4           // upload 4 parts in parallel
)
let uploader = ResumableUploader(client: client, strategy: strategy, configuration: config)
```
