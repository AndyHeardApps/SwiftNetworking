import Foundation

/// An `application/x-www-form-urlencoded` body built from ``Query`` items.
///
/// `FormURLEncoded` conforms to ``BodyContent``, so attach it to a request with
/// ``Request/body(_:)-83g4n``. You can also use the shorthand ``Request/body(formURLEncoded:)``
/// which accepts a ``Query`` directly.
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("auth/token")
///     .method(.post)
///     .body(FormURLEncoded {
///         Query.Item.string(key: "grant_type", value: "authorization_code")
///         Query.Item.string(key: "code", value: authCode)
///     })
/// ```
///
/// - SeeAlso: ``FormData``, ``Request/body(formURLEncoded:)``
public struct FormURLEncoded {

    // MARK: - Properties
    private let query: Query

    // MARK: - Initializers

    /// Creates a URL-encoded body from a ``Query`` value.
    ///
    /// - Parameter query: The query items to percent-encode into the body.
    public init(_ query: Query) {
        self.query = query
    }

    /// Creates a URL-encoded body using a ``QueryBuilder`` closure.
    ///
    /// - Parameter query: A result builder that produces the query parameters.
    public init(@QueryBuilder _ query: () -> Query) {
        self.query = query()
    }
}

// MARK: - Expressible by dictionary literal
extension FormURLEncoded: ExpressibleByDictionaryLiteral {

    public init(dictionaryLiteral elements: (String, String?)...) {

        let items = elements.map { key, value in
            Query.Item(
                key: key,
                values: value.map { [$0] }
            )
        }

        self.query = Query(items)
    }
}

// MARK: - Expressible by array literal
extension FormURLEncoded: ExpressibleByArrayLiteral {

    public init(arrayLiteral elements: (String, String?)...) {

        let items = elements.map { key, value in
            Query.Item(
                key: key,
                values: value.map { [$0] }
            )
        }

        self.query = Query(items)
    }
}

// MARK: - Expressible by string literal
extension FormURLEncoded: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.query = Query(stringLiteral: value)
    }
}

// MARK: - Body content
extension FormURLEncoded: BodyContent {

    public var contentType: ContentType {
        .formURLEncoded
    }

    consuming public func body() throws(SwiftNetworkingError) -> Data? {

        let encoded = query.queryItems
            .flatMap { item -> [String] in
                let key = item.key
                    .addingPercentEncoding(withAllowedCharacters: .formURLEncodedAllowed) ?? item.key
                guard
                    let values = item.values,
                    !values.isEmpty
                else {
                    return [key]
                }

                return values.map { value in
                    let encodedValue = value
                        .addingPercentEncoding(withAllowedCharacters: .formURLEncodedAllowed) ?? value
                    return "\(key)=\(encodedValue)"
                }
            }
            .joined(separator: "&")

        return encoded.isEmpty ? nil : encoded.data(using: .utf8)
    }
}

// MARK: - Custom string convertible
extension FormURLEncoded: CustomStringConvertible {
    
    public var description: String {

        """
        Form URL Encodable {
        \(query.description.inset(by: 1))
        }
        """
    }
}

// MARK: - Character set
private extension CharacterSet {

    static let formURLEncodedAllowed: CharacterSet = {
        var characterSet = CharacterSet.urlQueryAllowed
        characterSet.remove(charactersIn: "&=+#")
        
        return characterSet
    }()
}
