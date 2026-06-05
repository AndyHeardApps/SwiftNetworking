#  TODO

## Request DSL
- [x] DSL requests
- [x] Per request custom encoding / decoding
- [x] Per request custom encryption / body modification
- [x] Global header / query parameters
- [x] Request style configuration and global request defaults — a way to define a reusable baseline (base URL, default headers, timeout, cache policy, etc.) that is automatically applied to all requests, with per-request overrides taking precedence

## Client layer
- [x] DSL client (`Client`, `ClientModifier`, `SessionClient`, `AnyClient`)
- [x] Retry (`RetryModifier`, `RetryPolicy`)
- [x] Authentication (`AuthenticationModifier`, `AuthenticationProvider`)
- [x] Automatic re-auth — folded into `AuthenticationModifier` / `.authenticated(by:)` (refresh + resend once on 401)
- [x] Per-request automatic auth — attach an `AuthenticationProvider` at the `Request` DSL level, not just the `Client` level
- [x] Custom error handling and decoding — a `ClientModifier` that decodes 4xx/5xx response bodies into typed errors before they reach the caller
- [x] Logging — a `ClientModifier` that logs outgoing requests and incoming responses (`LoggingModifier`, `LogDetail`)

## Transport layer
- [x] Data task (`URLSessionDataNetworkTask`, upload/download progress streams, lifecycle state)
- [x] Upload task — `URLSessionUploadNetworkTask` conforming to `UploadNetworkTask`; add `uploadTask(for:from:)` to `NetworkSession` and `URLSessionNetworkSession`
- [x] Download task — `URLSessionDownloadNetworkTask` conforming to `DownloadNetworkTask`; add `downloadTask(for:)` to `NetworkSession` and `URLSessionNetworkSession`; resume data support via `cancelProducingResumeData()`
- [x] WebSocket task — `WebSocketNetworkTask` protocol + `URLSessionWebSocketNetworkTask` implementation
- [x] Certificate pinning — `URLSessionDelegate`-based pinning wired into `URLSessionNetworkSession`
- [x] Chunked / resumable uploads — orchestration over many ranged PUT requests (split, sequence/parallelize, per-part retry, ETag / upload-session tracking, finalize) in a higher-level uploader; the single ranged-PUT primitive (`.put` + `Content-Range` + `Data` slice) already exists. Stubbed in-code at `NetworkSession.swift` (`chunked-upload`).

## Infrastructure
- [x] Testability — `MockNetworkSession`, `MockDataNetworkTask`, `MockAuthenticationProvider`
- [x] Connection monitoring — `NWPathMonitor` integration; reachability as an `AsyncStream` (`ConnectionMonitor` + `waitingForConnectivity` client modifier)
- [x] Stream multicast / fan-out — a reusable broadcaster so one source `AsyncStream` can feed multiple listeners (each gets every value); generalizes the hand-rolled re-broadcast loop in `ConnectionMonitor`
- [x] Secret storage — keychain-backed `AuthenticationProvider` for persisting and retrieving tokens

## Higher-level protocols
- [ ] REST — opinionated `Endpoint` builder with CRUD convenience methods, base URL convention, JSON encode/decode by default — not pursued (decided against: the existing `Request` DSL already expresses these without a separate layer)
- [x] HTTP — lower-level raw HTTP utilities (chunked transfer via `Upload/` resumable uploader, multipart upload via `FormData`, SSE via `ServerSentEvents/`)
