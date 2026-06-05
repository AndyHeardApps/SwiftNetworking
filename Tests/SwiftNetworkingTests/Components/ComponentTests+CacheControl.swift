import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Cache control` {

        @Test
        func `no-cache description`() {

            let cc = CacheControl<EmptyAssociatedValue>.noCache

            #expect(cc.description == "no-cache")
        }

        @Test
        func `no-store description`() {

            let cc = CacheControl<EmptyAssociatedValue>.noStore

            #expect(cc.description == "no-store")
        }

        @Test
        func `no-transform description`() {

            let cc = CacheControl<EmptyAssociatedValue>.noTransform

            #expect(cc.description == "no-transform")
        }

        @Test
        func `max-age description`() {

            let cc = CacheControl<UInt>.maxAge(60)

            #expect(cc.description == "max-age=60")
        }

        @Test
        func `max-stale description`() {

            let cc = CacheControl<UInt>.maxStale(120)

            #expect(cc.description == "max-stale=120")
        }

        @Test
        func `min-fresh description`() {

            let cc = CacheControl<UInt>.minFresh(30)

            #expect(cc.description == "min-fresh=30")
        }

        @Test
        func `stale-if-error description`() {

            let cc = CacheControl<EmptyAssociatedValue>.staleIfError

            #expect(cc.description == "stale-if-error")
        }

        @Test
        func `string literal init`() {

            let control: CacheControl<EmptyAssociatedValue> = "custom-directive"

            #expect(control.rawValue == "custom-directive")
            #expect(control.description == "custom-directive")
        }

        @Test
        func `explicit init no associated value`() {

            let raw = "custom-directive"
            let cc = CacheControl<EmptyAssociatedValue>(raw)

            #expect(cc.rawValue == "custom-directive")
            #expect(cc.description == "custom-directive")
        }

        @Test
        func `explicit init with associated value`() {

            let raw = "s-maxage"
            let cc = CacheControl<UInt>(
                raw,
                300
            )

            #expect(cc.rawValue == "s-maxage")
            #expect(cc.description == "s-maxage=300")
        }
    }
}
