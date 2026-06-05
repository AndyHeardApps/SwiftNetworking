# Connection Monitoring

[← Back to README](../README.md)

`ConnectionMonitor` observes network reachability using `Network.framework` and broadcasts state changes to all subscribers.

---

## Basic usage

```swift
let monitor = ConnectionMonitor()
await monitor.start()

for await reachability in monitor.updates {
    switch reachability {
    case .reachable(.some(.wifi)):
        print("On Wi-Fi")
    case .reachable(.some(.cellular)):
        print("On cellular")
    case .reachable:
        print("Reachable")
    case .unreachable:
        print("Offline")
    }
}
```

---

## Waiting for connectivity

`waitUntilReachable()` suspends until the network is available, then returns. Useful for gating requests that should only run when online:

```swift
await monitor.waitUntilReachable()
let data = try await client.send(SyncRequest()).content
```

---

## Checking current state

```swift
let isOnline = await monitor.current.isReachable
```

---

## Custom reachability source

For testing, provide a custom `ReachabilitySource`:

```swift
final class MockReachabilitySource: ReachabilitySource {
    let (updates, continuation) = AsyncStream.makeStream(of: Reachability.self)

    func goOnline() { continuation.yield(.reachable(.wifi)) }
    func goOffline() { continuation.yield(.unreachable) }
}

let source = MockReachabilitySource()
let monitor = ConnectionMonitor(source)
await monitor.start()

source.goOffline()
source.goOnline()
```
