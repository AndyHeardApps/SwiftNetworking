import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct ErrorDecoding {

        // MARK: - Helpers
        private static func response(
            statusCode: StatusCode,
            json: String
        ) -> Response<Data> {
            Response(
                statusCode: statusCode,
                headers: Headers(),
                content: Data(json.utf8)
            )
        }

        // MARK: - Decodes a typed error body
        @Test
        func `a non-success body is decoded into the typed error`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Self.response(
                statusCode: .badRequest,
                json: #"{"code":"invalid","message":"bad input"}"#
            ))
            let client = SessionClient(session).decodingError(APIError.self)

            let error = await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().decode(User.self))
            }

            guard case let .server(statusCode, underlying) = error else {
                Issue.record("expected .server, got \(String(describing: error))")
                return
            }
            #expect(statusCode == .badRequest)
            #expect(underlying as? APIError == APIError(code: "invalid", message: "bad input"))
        }

        // MARK: - Fallback when the body doesn't decode
        @Test
        func `a non-success body that does not decode falls back to unexpectedStatusCode`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Self.response(
                statusCode: .badGateway,
                json: "not json"
            ))
            let client = SessionClient(session).decodingError(APIError.self)

            let error = await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().decode(User.self))
            }

            guard case let .unexpectedStatusCode(statusCode) = error else {
                Issue.record("expected .unexpectedStatusCode, got \(String(describing: error))")
                return
            }
            #expect(statusCode == .badGateway)
        }

        // MARK: - Success passes through
        @Test
        func `a success response runs the normal decode`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Self.response(
                statusCode: .ok,
                json: #"{"id":7}"#
            ))
            let client = SessionClient(session).decodingError(APIError.self)

            let response = try await client.send(Endpoint().decode(User.self))
            #expect(response.content == User(id: 7))
        }

        // MARK: - Fires without a request-level assertion
        @Test
        func `a non-success response is intercepted even without a request assertion`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Self.response(
                statusCode: .notFound,
                json: #"{"code":"missing","message":"nope"}"#
            ))
            let client = SessionClient(session).decodingError(APIError.self)

            let error = await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().decode(User.self))
            }

            guard case .server = error else {
                Issue.record("expected .server, got \(String(describing: error))")
                return
            }
        }

        // MARK: - Decoder override
        @Test
        func `a per-call decoder override is used for the error body`() async throws {

            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let session = MockNetworkSession()
            session.enqueue(Self.response(
                statusCode: .badRequest,
                json: #"{"error_code":"x","error_message":"y"}"#
            ))
            let client = SessionClient(session).decodingError(
                SnakeError.self,
                decoder: decoder
            )

            let error = await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().decode(User.self))
            }

            guard case let .server(_, underlying) = error else {
                Issue.record("expected .server, got \(String(describing: error))")
                return
            }
            #expect(underlying as? SnakeError == SnakeError(errorCode: "x", errorMessage: "y"))
        }

        // MARK: - Unconfigured client is unaffected
        @Test
        func `a client without decodingError still surfaces unexpectedStatusCode`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Self.response(
                statusCode: .badRequest,
                json: #"{"code":"invalid","message":"bad input"}"#
            ))
            let client = SessionClient(session)

            let error = await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(
                    Endpoint().response(DataResponse().assertSuccess())
                )
            }

            guard case .unexpectedStatusCode = error else {
                Issue.record("expected .unexpectedStatusCode, got \(String(describing: error))")
                return
            }
        }
    }
}

// MARK: - API error
extension `Client layer`.ErrorDecoding {

    private struct APIError: Error, Codable, Equatable {

        // MARK: Properties
        let code: String
        let message: String
    }
}

// MARK: - User
extension `Client layer`.ErrorDecoding {

    private struct User: Codable, Equatable {

        // MARK: Properties
        let id: Int
    }
}

// MARK: - Snake error
extension `Client layer`.ErrorDecoding {

    private struct SnakeError: Error, Codable, Equatable {

        // MARK: Properties
        let errorCode: String
        let errorMessage: String
    }
}
