import Foundation
import Testing
@testable import SwiftNetworking

extension `Response pipeline` {

    @Suite
    struct Modifier {

        @Test
        func `modifier transforms content`() throws {

            let input = Response(
                statusCode: .ok,
                headers: [:],
                content: Data("abcd".utf8)
            )

            let response = try LengthModifier().modify(input)

            #expect(response.content == 4)
        }

        @Test
        func `modifier receives the response status`() throws {

            let input = Response(
                statusCode: .notFound,
                headers: [:],
                content: "body"
            )

            let response = try StatusAwareModifier().modify(input)

            #expect(response.content == "404:body")
        }

        @Test
        func `map modifier wraps thrown error as unknown`() {

            struct Boom: Error {}

            let modifier = MapResponseModifier<Int, Int> { _ throws(SwiftNetworkingError) in
                throw .unknown(Boom())
            }

            let input = Response(
                statusCode: .ok,
                headers: [:],
                content: 1
            )

            #expect {
                try modifier.modify(input)
            } throws: { error in
                guard case SwiftNetworkingError.unknown = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `map modifier description`() {
            let modifier = MapResponseModifier<Int, Int> { $0 }
            #expect(modifier.description == "MapResponseModifier(<closure>)")
        }

        @Test
        func `peek modifier description`() {
            let modifier = PeekResponseModifier<Int> { _ in }
            #expect(modifier.description == "PeekResponseModifier(<closure>)")
        }

        @Test
        func `peek observes the response and forwards it unchanged`() throws {

            var observedStatusCode: StatusCode?
            let decoder = DataResponse()
                .peek { response in
                    observedStatusCode = response.statusCode
                }
            let response = try decode(
                decoder,
                data: Data("payload".utf8),
                statusCode: .accepted
            )

            #expect(observedStatusCode == .accepted)
            #expect(response.content == Data("payload".utf8))
            #expect(response.statusCode == .accepted)
        }
    }
}

// MARK: - Length modifier
extension `Response pipeline`.Modifier {

    struct LengthModifier: ResponseModifier {

        // MARK: Functions
        func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<Int> {

            response.map { data in
                data.count
            }
        }
    }
}

// MARK: - Status aware modifier
extension `Response pipeline`.Modifier {

    struct StatusAwareModifier: ResponseModifier {

        // MARK: Functions
        func modify(_ response: consuming Response<String>) throws(SwiftNetworkingError) -> Response<String> {

            response.map { body in
                "\(response.statusCode.rawValue):\(body)"
            }
        }
    }
}
