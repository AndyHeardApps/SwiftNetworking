import Foundation
import Testing
@testable import SwiftNetworking

extension `Response pipeline` {

    @Suite
    struct Composition {

        @Test
        func `single modifier transforms content and preserves status and headers`() throws {

            let decoder = DataResponse()
                .modifier(LengthModifier())

            let response = try decode(
                decoder,
                data: Data("abcde".utf8),
                statusCode: .accepted,
                headers: ["X-A": "b"]
            )

            #expect(response.content == 5)
            #expect(response.statusCode == .accepted)
            #expect(response.headers.values(forKey: "X-A")?.values == ["b"])
        }

        @Test
        func `chained modifiers apply innermost first`() throws {

            let decoder = DataResponse()
                .modifier(LengthModifier())
                .modifier(DoubleModifier())

            let response = try decode(
                decoder,
                data: Data("abc".utf8)
            )

            #expect(response.content == 6)
        }

        @Test
        func `map transforms content`() throws {

            let decoder = DataResponse()
                .map { data in
                    String(
                        decoding: data,
                        as: UTF8.self
                    )
                }

            let response = try decode(
                decoder,
                data: Data("hi".utf8)
            )

            #expect(response.content == "hi")
        }

        @Test
        func `map error is wrapped as unknown`() {

            struct Boom: Error {}

            let decoder = DataResponse()
                .map { _ throws(SwiftNetworkingError) in
                    throw .unknown(Boom())
                }

            #expect {
                try decode(
                    decoder,
                    data: Data()
                )
            } throws: { error in
                guard case SwiftNetworkingError.unknown = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `assert passes the response through when the status matches`() throws {

            let decoder = DataResponse()
                .assert(
                    statusCode: .ok,
                    .created
                )

            let response = try decode(
                decoder,
                data: Data("ok".utf8),
                statusCode: .created
            )

            #expect(response.content == Data("ok".utf8))
            #expect(response.statusCode == .created)
        }

        @Test
        func `assert throws when the status does not match`() {

            let decoder = DataResponse()
                .assert(
                    statusCode: .ok,
                    .created
                )

            #expect {
                try decode(
                    decoder,
                    data: Data(),
                    statusCode: .notFound
                )
            } throws: { error in
                guard case SwiftNetworkingError.unexpectedStatusCode(.notFound) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `assertSuccess passes for a 2xx status`() throws {

            let decoder = DataResponse()
                .assertSuccess()

            let response = try decode(
                decoder,
                data: Data("ok".utf8),
                statusCode: .created
            )

            #expect(response.content == Data("ok".utf8))
            #expect(response.statusCode == .created)
        }

        @Test
        func `assertSuccess throws for a non-2xx status`() {

            let decoder = DataResponse()
                .assertSuccess()

            #expect {
                try decode(
                    decoder,
                    data: Data(),
                    statusCode: .internalServerError
                )
            } throws: { error in
                guard case SwiftNetworkingError.unexpectedStatusCode(.internalServerError) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `assert statusCodeIn passes when the status is in range`() throws {

            let decoder = DataResponse()
                .assert(statusCodeIn: 200..<300)

            let response = try decode(
                decoder,
                data: Data("ok".utf8),
                statusCode: .ok
            )

            #expect(response.content == Data("ok".utf8))
        }

        @Test
        func `assert statusCodeIn throws when the status is outside range`() {

            let decoder = DataResponse()
                .assert(statusCodeIn: 200..<300)

            #expect {
                try decode(
                    decoder,
                    data: Data(),
                    statusCode: .badRequest
                )
            } throws: { error in
                guard case SwiftNetworkingError.unexpectedStatusCode(.badRequest) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `decode preserves a preceding modifier in the chain`() throws {

            let decoder = DataResponse()
                .assertSuccess()
                .decode(User.self)

            let response = try decode(
                decoder,
                data: Data(#"{"id":7}"#.utf8),
                statusCode: .ok
            )

            #expect(response.content == User(id: 7))
        }

        @Test
        func `decode runs the preceding assertion first`() {

            let decoder = DataResponse()
                .assertSuccess()
                .decode(User.self)

            #expect {
                try decode(
                    decoder,
                    data: Data(#"{"id":7}"#.utf8),
                    statusCode: .badRequest
                )
            } throws: { error in
                guard case SwiftNetworkingError.unexpectedStatusCode(.badRequest) = error else {
                    return false
                }

                return true
            }
        }
    }
}

// MARK: - Length modifier
extension `Response pipeline`.Composition {

    struct LengthModifier: ResponseModifier {

        // MARK: Functions
        func modify(_ response: Response<Data>) throws(SwiftNetworkingError) -> Response<Int> {

            response.map { data in
                data.count
            }
        }
    }
}

// MARK: - Double modifier
extension `Response pipeline`.Composition {

    struct DoubleModifier: ResponseModifier {

        // MARK: Functions
        func modify(_ response: Response<Int>) throws(SwiftNetworkingError) -> Response<Int> {

            response.map { value in
                value * 2
            }
        }
    }
}

// MARK: - User
extension `Response pipeline`.Composition {

    private struct User: Codable, Equatable {

        // MARK: Properties
        let id: Int
    }
}
