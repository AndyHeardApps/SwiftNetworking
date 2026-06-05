import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Status code` {

        @Test
        func `raw values`() {

            #expect(StatusCode.ok.rawValue == 200)
            #expect(StatusCode.created.rawValue == 201)
            #expect(StatusCode.notFound.rawValue == 404)
            #expect(StatusCode.internalServerError.rawValue == 500)
            #expect(StatusCode.unknown.rawValue == -1)
        }

        @Test
        func `raw value init`() {

            #expect(StatusCode(rawValue: 200) == .ok)
            #expect(StatusCode(rawValue: 404) == .notFound)
            #expect(StatusCode(rawValue: 9999) == nil)
        }

        @Test
        func `is error`() {

            let error: any Error = StatusCode.internalServerError

            #expect((error as? StatusCode) == .internalServerError)
        }

        @Test
        func `all cases is non empty`() {
            #expect(!StatusCode.allCases.isEmpty)
        }

        @Test
        func `is hashable`() {

            let set: Set<StatusCode> = [.ok, .created, .ok]

            #expect(set.count == 2)
        }

        @Test
        func `description contains code and phrase`() {

            #expect(StatusCode.ok.description == "200 OK")
            #expect(StatusCode.notFound.description == "404 Not Found")
            #expect(StatusCode.internalServerError.description == "500 Internal Server Error")
            #expect(StatusCode.teapot.description == "418 I'm a Teapot")
        }

        @Test(arguments: StatusCode.allCases)
        func `all cases have descriptions`(_ code: StatusCode) {

            let desc = code.description
            #expect(!desc.isEmpty)

            if code != .unknown {
                #expect(desc.contains(String(code.rawValue)))
            }
        }

        // MARK: - Categories
        @Test
        func `category booleans classify representative codes`() {

            #expect(StatusCode.switchingProtocols.isInformational)
            #expect(StatusCode.ok.isSuccess)
            #expect(StatusCode.movedPermanently.isRedirection)
            #expect(StatusCode.notFound.isClientError)
            #expect(StatusCode.internalServerError.isServerError)
        }

        @Test
        func `categories are mutually exclusive`() {

            let categories = [
                StatusCode.ok.isInformational,
                StatusCode.ok.isSuccess,
                StatusCode.ok.isRedirection,
                StatusCode.ok.isClientError,
                StatusCode.ok.isServerError
            ]
            #expect(categories.filter { $0 }.count == 1)
        }
    }
}
