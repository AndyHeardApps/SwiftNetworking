import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Content encoding` {

        @Test
        func `gzip`() {

            #expect(ContentEncoding.gzip.rawValue == "gzip")
            #expect(ContentEncoding.gzip.description == "gzip")
        }

        @Test
        func `deflate`() {

            #expect(ContentEncoding.deflate.description == "deflate")
        }

        @Test
        func `br`() {

            #expect(ContentEncoding.br.description == "br")
        }

        @Test
        func `string literal init`() {

            let enc: ContentEncoding = "zstd"

            #expect(enc.rawValue == "zstd")
        }

        @Test
        func `all presets`() {

            #expect(ContentEncoding.compress.rawValue == "compress")
            #expect(ContentEncoding.zstd.rawValue == "zstd")
            #expect(ContentEncoding.dcb.rawValue == "dcb")
            #expect(ContentEncoding.dcz.rawValue == "dcz")
            #expect(ContentEncoding.identity.rawValue == "identity")
            #expect(ContentEncoding.compress.description == "compress")
            #expect(ContentEncoding.identity.description == "identity")
        }

        @Test
        func `explicit init`() {

            let raw = "lz4"
            let enc = ContentEncoding(raw)

            #expect(enc.rawValue == "lz4")
            #expect(enc.description == "lz4")
        }
    }
}
