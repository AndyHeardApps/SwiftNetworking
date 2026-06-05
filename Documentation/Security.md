# Security

[← Back to README](../README.md)

---

## Certificate Pinning

Pass a `CertificatePinning` value to `URLSessionNetworkSession` to reject TLS connections whose certificate chain doesn't match a known pin.

```swift
let pinning = CertificatePinning(
    host: "api.example.com",
    to: [
        .publicKeyHash(base64: "abc123...") ?? .publicKey(Data()),
    ]
)

let client = SessionClient(
    URLSessionNetworkSession(pinning: pinning)
)
```

Pin multiple hosts:

```swift
let pinning = CertificatePinning([
    "api.example.com": [.publicKeyHash(base64: "abc123...") ?? .publicKey(Data())],
    "cdn.example.com": [.certificateHash(base64: "def456...") ?? .certificate(Data())],
])
```

### Pin types

| Case | What is compared |
|---|---|
| `.publicKey(data)` | SHA-256 hash of the certificate's SubjectPublicKeyInfo (SPKI) |
| `.certificate(data)` | SHA-256 hash of the full DER-encoded certificate |

Use public-key pins where possible — they survive certificate renewals as long as the key pair stays the same.

---

## Keychain storage

`Keychain` is a `SecretStore` backed by the system keychain. It's used by `OAuthAuthenticationProvider` to persist tokens.

```swift
let store = Keychain(
    service: "com.example.myapp",
    accessibility: .afterFirstUnlock   // accessible in background
)
```

### Accessibility levels

| Case | When accessible |
|---|---|
| `.whenUnlocked` | Only while the device is unlocked |
| `.afterFirstUnlock` | Any time after the first unlock since boot (default) |
| `.whenUnlockedThisDeviceOnly` | Like `.whenUnlocked`, not backed up |
| `.afterFirstUnlockThisDeviceOnly` | Like `.afterFirstUnlock`, not backed up |

### Custom `SecretStore`

For testing or alternative backends, implement `SecretStore`:

```swift
import Synchronization

final class InMemorySecretStore: SecretStore {
    private let storage = Mutex<[String: Data]>([:])

    func data(forKey key: String) -> Data? { storage.withLock { $0[key] } }
    func setData(_ data: Data, forKey key: String) { storage.withLock { $0[key] = data } }
    func removeData(forKey key: String) { storage.withLock { $0[key] = nil } }
}
```
