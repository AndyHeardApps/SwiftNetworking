import Foundation
import SwiftNetworking
import Testing

struct BodyAssertion: @unchecked Sendable {

    // MARK: - Properties
    private let _verify: (Data?, SourceLocation) -> Void

    // MARK: - Initializer
    private init(_ verify: @escaping (Data?, SourceLocation) -> Void) {
        self._verify = verify
    }

    // MARK: - Functions
    func verify(
        _ data: Data?,
        sourceLocation: SourceLocation
    ) {
        _verify(
            data,
            sourceLocation
        )
    }
}

// MARK: - Static types
extension BodyAssertion {

    static let none = BodyAssertion { data, sourceLocation in
        #expect(data == nil, sourceLocation: sourceLocation)
    }

    static func data(_ expected: Data) -> BodyAssertion {

        BodyAssertion { data, sourceLocation in
            #expect(data == expected, sourceLocation: sourceLocation)
        }
    }

    static func string(
        _ expected: String,
        encoding: String.Encoding = .utf8
    ) -> BodyAssertion {

        BodyAssertion { data, sourceLocation in
            let actual = data.flatMap {
                String(
                    data: $0,
                    encoding: encoding
                )
            }
            #expect(actual == expected, sourceLocation: sourceLocation)
        }
    }

    static func json<Body: Decodable & Equatable>(
        _ expected: Body,
        decoder: JSONDecoder = JSONDecoder()
    ) -> BodyAssertion {

        BodyAssertion { data, sourceLocation in
            guard let data else {
                Issue.record(
                    "Expected JSON body, but body was nil",
                    sourceLocation: sourceLocation
                )
                return
            }

            do {
                let decoded = try decoder.decode(
                    Body.self,
                    from: data
                )
                #expect(decoded == expected, sourceLocation: sourceLocation)
            } catch {
                Issue.record(
                    "JSON decoding failed: \(error)",
                    sourceLocation: sourceLocation
                )
            }
        }
    }

    static func jsonObject(_ verify: @escaping ([String: Any]) -> Void) -> BodyAssertion {

        BodyAssertion { data, sourceLocation in
            guard let data else {
                Issue.record(
                    "Expected JSON body, but body was nil",
                    sourceLocation: sourceLocation
                )
                return
            }

            do {
                let object = try JSONSerialization.jsonObject(with: data)

                guard let dictionary = object as? [String: Any] else {
                    Issue.record(
                        "Expected JSON object, got \(type(of: object))",
                        sourceLocation: sourceLocation
                    )
                    return
                }

                verify(dictionary)
            } catch {
                Issue.record(
                    "JSON serialization failed: \(error)",
                    sourceLocation: sourceLocation
                )
            }
        }
    }

    static func formData(
        boundary: String,
        @FormDataBuilder _ verify: @escaping () -> FormData
    ) -> BodyAssertion {

        BodyAssertion { data, sourceLocation in
            do {
                let expected = try verify()
                    .withBoundary(boundary)
                    .body()
                #expect(data == expected, sourceLocation: sourceLocation)
            } catch {
                Issue.record(
                    "Incorrect Form Data",
                    sourceLocation: sourceLocation
                )
            }
        }
    }
}
