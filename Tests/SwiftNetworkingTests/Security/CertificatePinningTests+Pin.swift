import Foundation
import Testing
@testable import SwiftNetworking

extension `Certificate pinning` {

    @Suite
    struct Pins {

        // MARK: - Base64 factories
        @Test
        func `valid base64 builds a public key pin`() throws {

            let bytes = Data(
                repeating: 0xab,
                count: 32
            )

            let pin = try #require(
                CertificatePinning.Pin.publicKeyHash(base64: bytes.base64EncodedString())
            )

            #expect(pin == .publicKey(bytes))
        }

        @Test
        func `valid base64 builds a certificate pin`() throws {

            let bytes = Data(
                repeating: 0xcd,
                count: 32
            )

            let pin = try #require(
                CertificatePinning.Pin.certificateHash(base64: bytes.base64EncodedString())
            )

            #expect(pin == .certificate(bytes))
        }

        @Test
        func `malformed base64 returns nil`() {

            #expect(CertificatePinning.Pin.publicKeyHash(base64: "not base64!") == nil)
            #expect(CertificatePinning.Pin.certificateHash(base64: "not base64!") == nil)
        }

        // MARK: - Initializers
        @Test
        func `single host initializer populates the host map`() {

            let pin = CertificatePinning.Pin.certificate(Data(
                repeating: 1,
                count: 32
            ))

            let pinning = CertificatePinning(
                host: "example.com",
                to: [pin]
            )

            #expect(pinning.pinsByHost == ["example.com": [pin]])
        }
    }
}
