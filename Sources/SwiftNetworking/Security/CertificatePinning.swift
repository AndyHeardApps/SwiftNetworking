import Foundation

/// Certificate-pinning rules that restrict which TLS certificates a host may present.
///
/// Pass a `CertificatePinning` value to ``URLSessionNetworkSession/init(session:pinning:)``
/// to reject connections whose server certificate or public key does not match a known pin:
///
/// ```swift
/// let pinning = CertificatePinning(
///     host: "api.example.com",
///     to: [.publicKeyHash(base64: "abc123...") ?? .publicKey(Data())]
/// )
/// let client = SessionClient(URLSessionNetworkSession(pinning: pinning))
/// ```
///
/// Pinning is evaluated for each host individually; hosts without pins are accepted without
/// extra validation.
///
/// - SeeAlso: ``URLSessionNetworkSession``, ``CertificatePinning/Pin``
public struct CertificatePinning: Sendable {

    // MARK: - Properties
    let pinsByHost: [String: Set<Pin>]

    // MARK: - Initializer

    /// Creates a pinning configuration from a dictionary of hosts to pin sets.
    ///
    /// - Parameter pinsByHost: A mapping of hostname to the set of accepted pins for that host.
    public init(_ pinsByHost: [String: Set<Pin>]) {
        self.pinsByHost = pinsByHost
    }

    /// Creates a pinning configuration for a single host.
    ///
    /// - Parameters:
    ///   - host: The hostname to pin (e.g. `"api.example.com"`).
    ///   - pins: The set of certificate or public-key pins accepted for that host.
    public init(
        host: String,
        to pins: Set<Pin>
    ) {
        self.pinsByHost = [host: pins]
    }
}

// MARK: - Pin
extension CertificatePinning {

    /// A single pin that a server certificate chain must satisfy.
    ///
    /// Use ``publicKeyHash(base64:)`` or ``certificateHash(base64:)`` to create pins from
    /// pre-computed SHA-256 hashes rather than raw bytes.
    public enum Pin: Sendable, Hashable {

        // MARK: Cases

        /// A SHA-256 hash of the certificate's SubjectPublicKeyInfo (SPKI) structure.
        case publicKey(Data)

        /// A SHA-256 hash of the full DER-encoded certificate.
        case certificate(Data)
    }
}

// MARK: - Base64 factories
extension CertificatePinning.Pin {

    /// Creates a public-key pin from a base64-encoded SHA-256 hash of the SPKI.
    ///
    /// Returns `nil` if `base64` is not valid base64.
    public static func publicKeyHash(base64: String) -> CertificatePinning.Pin? {
        Data(base64Encoded: base64).map(CertificatePinning.Pin.publicKey)
    }

    /// Creates a certificate pin from a base64-encoded SHA-256 hash of the DER certificate.
    ///
    /// Returns `nil` if `base64` is not valid base64.
    public static func certificateHash(base64: String) -> CertificatePinning.Pin? {
        Data(base64Encoded: base64).map(CertificatePinning.Pin.certificate)
    }
}

// MARK: - Custom string convertible
extension CertificatePinning: CustomStringConvertible {

    public var description: String {

        let hosts = pinsByHost
            .sorted { $0.key < $1.key }
            .map { "\($0.key): \($0.value.count) pin(s)" }
        guard !hosts.isEmpty else {
            return "CertificatePinning { (empty) }"
        }

        return "CertificatePinning {\n\(hosts.joined(separator: "\n").inset(by: 1))\n}"
    }
}
