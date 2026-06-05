import Foundation
import Security
import Testing
@testable import SwiftNetworking

extension `Certificate pinning` {

    @Suite
    struct Evaluation {

        // MARK: - Fixtures
        // Self-signed EC P-256 certificate, CN=pinning.test, generated for these tests only.
        private static let fixtureDER = Data(
            base64Encoded: """
            MIIBgzCCASmgAwIBAgIUdqaQbYUPCyu6gp25WScI3+TVon0wCgYIKoZIzj0EAwIw\
            FzEVMBMGA1UEAwwMcGlubmluZy50ZXN0MB4XDTI2MDYwMzE2NTYyOVoXDTM2MDUz\
            MTE2NTYyOVowFzEVMBMGA1UEAwwMcGlubmluZy50ZXN0MFkwEwYHKoZIzj0CAQYI\
            KoZIzj0DAQcDQgAEl4juyGVpznUSftNZ9/VDfty9vF6P+KKAjoyrXtBDfq1IO4DB\
            g8QhZAhZu3NgsKw4GTd1wp3yM4iiKYNo2mZbdaNTMFEwHQYDVR0OBBYEFMJ/vaOw\
            UoLHV6SzymH/ZZzscUniMB8GA1UdIwQYMBaAFMJ/vaOwUoLHV6SzymH/ZZzscUni\
            MA8GA1UdEwEB/wQFMAMBAf8wCgYIKoZIzj0EAwIDSAAwRQIhAPW2GvaY7jnXKlnc\
            I5cfG+mhHkNggz585Ey7X9Kv4eefAiB9E2qLB8G+PiR+8YANWk9b1FXWbQO9CK3\
            PCqZp3p3v/w==
            """
        )!

        private static let host = "pinning.test"

        private static func certificate() -> SecCertificate {
            SecCertificateCreateWithData(
                nil,
                fixtureDER as CFData
            )!
        }

        private static func trust() -> SecTrust {

            let certificate = certificate()
            var trust: SecTrust?
            SecTrustCreateWithCertificates(
                certificate,
                SecPolicyCreateBasicX509(),
                &trust
            )
            let serverTrust = trust!
            SecTrustSetAnchorCertificates(
                serverTrust,
                [certificate] as CFArray
            )
            SecTrustSetAnchorCertificatesOnly(
                serverTrust,
                true
            )
            return serverTrust
        }

        // MARK: - Accept
        @Test
        func `a matching certificate hash is accepted`() {

            let expected = CertificatePinning.sha256(Self.fixtureDER)
            let pinning = CertificatePinning(
                host: Self.host,
                to: [.certificate(expected)]
            )

            let outcome = pinning.evaluate(
                serverTrust: Self.trust(),
                host: Self.host
            )

            #expect(outcome == .accept)
        }

        @Test
        func `a matching public key hash is accepted`() throws {

            let spki = try #require(
                CertificatePinning.subjectPublicKeyInfo(of: Self.certificate())
            )
            let expected = CertificatePinning.sha256(spki)
            let pinning = CertificatePinning(
                host: Self.host,
                to: [.publicKey(expected)]
            )

            let outcome = pinning.evaluate(
                serverTrust: Self.trust(),
                host: Self.host
            )

            #expect(outcome == .accept)
        }

        // MARK: - Reject
        @Test
        func `a mismatched hash is rejected`() {

            let wrong = Data(
                repeating: 0,
                count: 32
            )
            let pinning = CertificatePinning(
                host: Self.host,
                to: [.certificate(wrong)]
            )

            let outcome = pinning.evaluate(
                serverTrust: Self.trust(),
                host: Self.host
            )

            #expect(outcome == .reject)
        }

        // MARK: - No pins
        @Test
        func `an unpinned host defers to default handling`() {

            let expected = CertificatePinning.sha256(Self.fixtureDER)
            let pinning = CertificatePinning(
                host: "other.test",
                to: [.certificate(expected)]
            )

            let outcome = pinning.evaluate(
                serverTrust: Self.trust(),
                host: Self.host
            )

            #expect(outcome == .noPins)
        }
    }
}
