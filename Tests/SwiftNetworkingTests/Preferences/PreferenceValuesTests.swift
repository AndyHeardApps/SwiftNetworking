import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct `Preferences` {

    @Suite
    struct Values {

        @Test
        func `an unset key returns its default value`() {

            let values = PreferenceValues()

            #expect(values[LastKey.self] == "default")
            #expect(values[SumKey.self] == 0)
            #expect(values.requestAuthentication == nil)
        }

        @Test
        func `merge with the default reduce keeps the last contribution`() {

            var values = PreferenceValues()

            values.merge(
                LastKey.self,
                "a"
            )
            values.merge(
                LastKey.self,
                "b"
            )

            #expect(values[LastKey.self] == "b")
        }

        @Test
        func `merge with a combinable reduce accumulates`() {

            var values = PreferenceValues()

            values.merge(
                SumKey.self,
                1
            )
            values.merge(
                SumKey.self,
                2
            )
            values.merge(
                SumKey.self,
                3
            )

            #expect(values[SumKey.self] == 6)
        }

        @Test
        func `a combinable preference reduces across a request chain`() throws {

            let request = Endpoint()
                .preference(
                    SumKey.self,
                    value: 1
                )
                .preference(
                    SumKey.self,
                    value: 2
                )
                .preference(
                    SumKey.self,
                    value: 3
                )

            let (_, _, preferences) = try Renderer().prepare(
                request,
                configuration: .init()
            )

            #expect(preferences[SumKey.self] == 6)
        }

        @Test
        func `a keypath preference round-trips through the bag`() {

            var values = PreferenceValues()
            let authentication = RequestAuthentication(
                authenticate: { $0 },
                reauthenticate: { $0 }
            )

            values[keyPath: \.requestAuthentication] = authentication

            #expect(values.requestAuthentication != nil)
        }

        @Test
        func `description contains PreferenceValues header`() {

            var values = PreferenceValues()
            values.merge(LastKey.self, "test-value")

            #expect(values.description.contains("PreferenceValues"))
        }

        @Test
        func `no preference set leaves the authentication nil after render`() throws {

            let request = Endpoint()

            let (_, _, preferences) = try Renderer().prepare(
                request,
                configuration: .init()
            )

            #expect(preferences.requestAuthentication == nil)
        }
    }
}

// MARK: - Last key
extension `Preferences`.Values {

    // Default `reduce` (last contribution wins).
    private struct LastKey: PreferenceKey {

        // Static properties
        static let defaultValue = "default"
    }
}

// MARK: - Sum key
extension `Preferences`.Values {

    // Custom combinable `reduce` (accumulates).
    private struct SumKey: PreferenceKey {

        // Static properties
        static let defaultValue = 0

        // Functions
        static func reduce(
            value: inout Int,
            nextValue: () -> Int
        ) {
            value += nextValue()
        }
    }
}
