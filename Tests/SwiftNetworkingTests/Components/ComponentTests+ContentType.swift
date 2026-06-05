import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Content type` {

        @Test
        func `json`() {

            #expect(ContentType.json.rawValue == "application/json")
            #expect(ContentType.json.description == "application/json")
        }

        @Test
        func `xml`() {

            #expect(ContentType.xml.rawValue == "application/xml")
        }

        @Test
        func `text plain`() {

            #expect(ContentType.textPlain.rawValue == "text/plain")
        }

        @Test
        func `string literal init`() {

            let ct: ContentType = "application/custom"

            #expect(ct.rawValue == "application/custom")
            #expect(ct.description == "application/custom")
        }

        @Test
        func `presets`() {

            #expect(ContentType.octetStream.rawValue == "application/octet-stream")
            #expect(ContentType.textHTML.rawValue == "text/html")
            #expect(ContentType.formURLEncoded.rawValue == "application/x-www-form-urlencoded")
            #expect(ContentType.multipartFormData.rawValue == "multipart/form-data")
            #expect(ContentType.imageJPEG.rawValue == "image/jpeg")
            #expect(ContentType.imagePNG.rawValue == "image/png")
            #expect(ContentType.pdf.rawValue == "application/pdf")
            #expect(ContentType.octetStream.description == "application/octet-stream")
        }

        @Test
        func `explicit init`() {

            let raw = "text/css"
            let ct = ContentType(raw)

            #expect(ct.rawValue == "text/css")
            #expect(ct.description == "text/css")
        }
    }
}
