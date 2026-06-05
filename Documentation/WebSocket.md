# WebSocket

[← Back to README](../README.md)

---

## Opening a connection

Use `SessionClient.webSocket(_:sending:receiving:)` to open a WebSocket connection. The method renders the request, applies authentication, and returns a `WebSocketConnection` ready to `open()`.

```swift
let connection = try await client.webSocket(
    ChatRoomRequest(roomID: "general"),
    sending: ChatMessage.self,
    receiving: ChatEvent.self
)
await connection.open()
```

---

## Defining message types

Conform to `WebSocketIncomingMessage` to decode inbound frames, and `WebSocketOutgoingMessage` to encode outbound frames.

```swift
struct ChatEvent: WebSocketIncomingMessage, Decodable {
    let sender: String
    let text: String

    init(_ message: WebSocketMessage) throws(SwiftNetworkingError) {
        self = try message.decoded(ChatEvent.self)
    }
}

struct ChatMessage: WebSocketOutgoingMessage, Encodable {
    let text: String

    func encode() throws(SwiftNetworkingError) -> WebSocketMessage {
        try .json(self)
    }
}
```

`String` and `WebSocketMessage` already conform to both protocols, so you can use them directly for untyped connections.

---

## Receiving messages

```swift
Task {
    do {
        for try await event in connection.messages {
            print("\(event.sender): \(event.text)")
        }
    } catch {
        print("Connection closed: \(error)")
    }
}
```

---

## Sending messages

```swift
try await connection.send(ChatMessage(text: "Hello!"))
```

---

## Closing the connection

```swift
await connection.close()                                  // normal closure
await connection.close(with: .goingAway, reason: nil)     // with a close code
```

---

## Keepalive

Pass a `WebSocketKeepalive` to automatically ping the server at a regular interval. The connection closes automatically if a ping times out.

```swift
let connection = try await client.webSocket(
    ChatRoomRequest(roomID: "general"),
    sending: ChatMessage.self,
    receiving: ChatEvent.self,
    keepalive: WebSocketKeepalive(
        interval: .seconds(30),
        timeout: .seconds(10)
    )
)
```

---

## Observing lifecycle events

```swift
Task {
    for await event in connection.events {
        switch event {
        case .opened(let protocolName):
            print("Connected, protocol: \(protocolName ?? "none")")
        case .closed(let code, _):
            print("Closed with code: \(code)")
        }
    }
}
```
