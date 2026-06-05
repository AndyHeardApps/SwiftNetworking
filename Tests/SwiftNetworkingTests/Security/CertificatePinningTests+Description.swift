import Foundation
import Testing
@testable import SwiftNetworking

extension `Certificate pinning` {

    @Suite
    struct Description {

        @Test
        func `dictionary initializer builds pinsByHost`() {

            let pin = CertificatePinning.Pin.publicKey(Data([0x01, 0x02]))
            let pinning = CertificatePinning(["api.example.com": [pin]])

            #expect(pinning.pinsByHost["api.example.com"] == [pin])
        }

        @Test
        func `description for empty pinning`() {

            let pinning = CertificatePinning([:])

            #expect(pinning.description == "CertificatePinning { (empty) }")
        }

        @Test
        func `description lists hosts alphabetically`() {

            let pin = CertificatePinning.Pin.publicKey(Data([0x01]))
            let pinning = CertificatePinning([
                "b.example.com": [pin],
                "a.example.com": [pin]
            ])

            let desc = pinning.description
            #expect(desc.contains("a.example.com"))
            #expect(desc.contains("b.example.com"))
            let aRange = desc.range(of: "a.example.com")!
            let bRange = desc.range(of: "b.example.com")!
            #expect(aRange.lowerBound < bRange.lowerBound)
        }
    }
}
