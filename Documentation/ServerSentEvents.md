# Server-Sent Events

[← Back to README](../README.md)

---

## Opening a connection

```swift
let connection = try await client.serverSentEvents(StockPriceRequest())
await connection.open()
```

`Accept: text/event-stream` is added automatically if not already present.

---

## Consuming events

```swift
for try await event in connection.events {
    print("[\(event.event?.rawValue ?? "message")] \(event.data)")
}
```

---

## Decoding event payloads

Use `event.decoded(_:)` to parse the `data` field as JSON:

```swift
for try await event in connection.events {
    let update = try event.decoded(StockUpdate.self)
    print("\(update.symbol): \(update.price)")
}
```

---

## Closing the connection

```swift
await connection.close()
```

---

## Reconnecting

The `lastEventID` property tracks the most recently received event ID. Pass it as the `Last-Event-ID` header when reconnecting so the server can resume the stream:

```swift
let lastEventID = await connection.lastEventID

let reconnect = StockPriceRequest()
    .headers {
        if let lastEventID {
            Headers.Header(key: .init("Last-Event-ID"), value: lastEventID.rawValue)
        }
    }

let newConnection = try await client.serverSentEvents(reconnect)
await newConnection.open()
```

---

## Event structure

Each `ServerSentEvent` has:

| Property | Type | Description |
|---|---|---|
| `id` | `ServerSentEvent.ID?` | Value of the `id:` field |
| `event` | `ServerSentEvent.EventType?` | Value of the `event:` field (`nil` = `"message"`) |
| `data` | `String` | Concatenated `data:` lines |
| `retry` | `Duration?` | Reconnection hint from `retry:` field |
