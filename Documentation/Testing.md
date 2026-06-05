# Testing

[← Back to README](../README.md)

`SwiftNetworkingTesting` provides `MockNetworkSession` and friends so you can test your networking code without a live server. Add it to your test target and swap the real session for the mock.

---

## Setup

Add `SwiftNetworkingTesting` to your test target in `Package.swift`:

```swift
.testTarget(
    name: "MyAppTests",
    dependencies: [
        "MyApp",
        .product(name: "SwiftNetworkingTesting", package: "SwiftNetworking"),
    ]
)
```

Then in your test file:

```swift
import Testing
import SwiftNetworking
import SwiftNetworkingTesting

@Test func fetchUserReturnsDecodedValue() async throws {
    let session = MockNetworkSession()
    let client = SessionClient(session)

    session.stub(.method(.get) && .host("api.example.com"), .json(User(id: 1, name: "Alice")))

    let user = try await client.send(GetUser(id: 1)).content
    #expect(user.name == "Alice")
}
```

---

## Stubbing responses

### Matcher-scoped stubs

`stub(_:_:)` attaches a response to requests that satisfy a `RequestMatcher`. When the stub sequence runs out, the last response repeats.

```swift
// Single response — repeats forever
session.stub(.method(.get), .json(User(id: 1, name: "Alice")))

// Sequence — first call returns 200, subsequent calls return 404
session.stub(.method(.delete), responses: [.ok(), .notFound])
```

### Fallback queue

`enqueue(_:)` adds a response to a FIFO queue that applies to any request with no matching stub. Useful for simple tests where you don't care which endpoint is called.

```swift
session.enqueue(.json(User(id: 1, name: "Alice")))
session.enqueue(.ok())
```

### Choosing between stub and enqueue

| | `stub(_:_:)` | `enqueue(_:)` |
|---|---|---|
| Scoped to specific requests | ✅ | ❌ |
| Works with strict mode | ✅ | ❌ |
| Order-dependent | No | Yes (FIFO) |

---

## Request matchers

`RequestMatcher` is an indirect enum. Combine cases with `&&`, `||`, and prefix `!`:

```swift
// Method + host
session.stub(.method(.get) && .host("api.example.com"), .json(User(id: 1, name: "Alice")))

// Path prefix (matches /users/1, /users/2, ...)
session.stub(.pathPrefix(["users"]), .ok())

// Custom predicate
session.stub(.custom { $0.bearerToken != nil }, .json(User(id: 1, name: "Alice")))

// Negation
session.stub(!.method(.post), .ok())
```

---

## Asserting requests

After your code runs, use the assertion helpers to verify which requests were made:

```swift
// At least one matching request was made
session.expectRequest(.method(.get))

// Inspect the first matching request
session.expectRequest(.method(.post)) { request in
    #expect(request.bearerToken != nil)
}

// Exact call count
session.expectRequestCount(.host("api.example.com"), 3)

// No matching request was made
session.expectNoRequest(.method(.delete))
```

All helpers integrate with swift-testing: failures are recorded as `Issue`s at the call site.

---

## Inspecting request content

`PreparedRequest` has inspection helpers added by `SwiftNetworkingTesting`:

```swift
session.expectRequest(.method(.post)) { request in
    // Bearer token from Authorization header
    #expect(request.bearerToken == "my-token")

    // Individual header value
    #expect(request.headerValue(.contentType) == "application/json")

    // Query parameter
    #expect(request.queryValue("limit") == "20")

    // JSON-decode the request body
    let payload = try? request.decodedBody(CreateUserRequest.self)
    #expect(payload?.name == "Alice")
}
```

---

## Downloads

Register download responses with `stubDownload(_:_:)`:

```swift
let data = Data("file content".utf8)
session.stubDownload(.any, .data(data))

// Or point to an existing fixture file
session.stubDownload(.any, .file(fixtureURL))

let destination = FileManager.default.temporaryDirectory.appendingPathComponent("report")
let fileURL = try await client.download(DownloadReport(id: 1), to: destination).content
```

---

## WebSocket testing

Use `MockWebSocketScript` to queue incoming messages, then access `lastWebSocketTask` after the connection is created:

```swift
session.stubWebSocket(.any, .text("ping", "pong"))

let connection = try await client.webSocket(
    ChatRequest(),
    sending: WebSocketMessage.self,
    receiving: WebSocketMessage.self
)
await connection.open()

// Verify a message the client sent
let task = session.lastWebSocketTask!
#expect(task.sentMessages.contains(.text("hello")))

// Simulate a server close
task.emit(.closed(.normalClosure, reason: nil))
```

To test keepalive logic, use `.droppingPongs()`:

```swift
session.stubWebSocket(.any, MockWebSocketScript().droppingPongs())
```

---

## SSE testing

Use `MockServerSentEventsScript` to queue events:

```swift
let events = [
    ServerSentEvent(event: .init("update"), data: #"{"price": 42}"#),
    ServerSentEvent(event: .init("update"), data: #"{"price": 43}"#),
]
session.stubServerSentEvents(.any, .events(events))

let connection = try await client.serverSentEvents(StockFeedRequest())
await connection.open()

var received: [String] = []
for try await event in connection.events {
    received.append(event.data)
}

#expect(received.count == 2)
```

To simulate a mid-stream error:

```swift
let script = MockServerSentEventsScript.events(events).failing(with: .transport(URLError(.networkConnectionLost)))
session.stubServerSentEvents(.any, script)
```

---

## Strict mode

Enable strict mode to make any unmatched request fail immediately — useful for catching unexpected network calls:

```swift
let session = MockNetworkSession(strict: true)
let client = SessionClient(session)

// Any request without a matching stub throws UnmatchedRequest
session.stub(.method(.get), .ok())
```

Without strict mode, unmatched requests receive an empty fallback response. With strict mode, they throw `SwiftNetworkingError.transport(MockNetworkSession.UnmatchedRequest(...))`.
