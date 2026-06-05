import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Cache policy` {

        @Test
        func `descriptions`() {

            #expect(CachePolicy.useProtocolCachePolicy.description == "useProtocolCachePolicy")
            #expect(CachePolicy.reloadIgnoringLocalCacheData.description == "reloadIgnoringLocalCacheData")
            #expect(CachePolicy.returnCacheDataElseLoad.description == "returnCacheDataElseLoad")
            #expect(CachePolicy.returnCacheDataDontLoad.description == "returnCacheDataDontLoad")
            #expect(CachePolicy.reloadRevalidatingCacheData.description == "reloadRevalidatingCacheData")
        }

        @Test
        func `all descriptions`() {

            #expect(CachePolicy.reloadIgnoringLocalAndRemoteCacheData.description == "reloadIgnoringLocalAndRemoteCacheData")
            #expect(CachePolicy.reloadIgnoringCacheData.description == "reloadIgnoringCacheData")
        }
    }
}
