import Foundation

/// A `multipart/form-data` body built from an ordered list of ``FormData/Item`` parts.
///
/// `FormData` conforms to ``BodyContent``, so pass it directly to ``Request/body(_:)-83g4n``
/// or use the builder overload ``Request/body(boundary:_:)-8i3kl`` to construct parts inline:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("profile")
///     .method(.patch)
///     .body {
///         FormData.Item(name: "username", "alice")
///         FormData.Item(name: "bio", "Swift developer")
///     }
/// ```
///
/// The boundary is generated automatically but can be supplied explicitly for reproducible tests.
///
/// - SeeAlso: ``FormData/Item``, ``FormURLEncoded``, ``Request/body(boundary:_:)-8i3kl``
public struct FormData {

    // MARK: - Properties
    private let items: [FormData.Item]
    private let boundary: String
    private let boundaryLine: Data
    private let closingLine: Data
    private let crlf: Data

    // MARK: - Initializer

    /// Creates form data from an array of parts, optionally specifying the MIME boundary.
    ///
    /// In production code prefer the no-boundary form; the default generates a random boundary
    /// for you. Supply an explicit boundary only when reproducibility matters — such as in tests.
    ///
    /// - Parameters:
    ///   - items: The ordered form fields and file attachments.
    ///   - boundary: The MIME boundary string. Defaults to a randomly generated value.
    ///
    /// - Important: The boundary string must not appear anywhere in the serialised part data.
    public init(
        _ items: [FormData.Item],
        boundary: String = FormData.randomBoundary()
    ) {

        self.items = items
        self.boundary = boundary
        self.boundaryLine = Data("--\(boundary)\r\n".utf8)
        self.closingLine = Data("--\(boundary)--\r\n".utf8)
        self.crlf = Data("\r\n".utf8)
    }
}

// MARK: - Body content
extension FormData: BodyContent {

    public var contentType: ContentType {
        ContentType("multipart/form-data; boundary=\(boundary)")
    }

    public func body() throws(SwiftNetworkingError) -> Data? {

        var result = Data()

        func appendPart(_ item: some FormDataItemRepresentable) throws(SwiftNetworkingError) {

            result += boundaryLine

            for header in item.headers {
                for value in header.values {
                    result += Data("\(header.key.rawValue): \(value)\r\n".utf8)
                }
            }

            result += crlf

            if let partData = try item.data() {
                result += partData
            }

            result += crlf
        }

        for item in items {
            try appendPart(item)
        }

        result += closingLine
        return result
    }
}

// MARK: - Boundary
extension FormData {

    /// Generates a random MIME boundary string.
    ///
    /// Returns a `"Boundary-<UUID>"` string guaranteed to be unique across calls. The
    /// ``FormData`` initializer and ``Request/body(boundary:_:)-8i3kl`` call this automatically
    /// when no boundary is supplied.
    public static func randomBoundary() -> String {
        "Boundary-\(UUID().uuidString)"
    }

    /// Returns a copy of this form data using a different boundary string.
    ///
    /// - Parameter boundary: The replacement boundary. Must not appear in any part's data.
    /// - Returns: A new `FormData` value with the specified boundary.
    public consuming func withBoundary(_ boundary: String) -> FormData {

        FormData(
            items,
            boundary: boundary
        )
    }
}

// MARK: - Custom string convertible
extension FormData: CustomStringConvertible {
    
    public var description: String {

        """
        FormData {
            boundary: \(boundary)
            items:
        \(items.map(\.description).joined(separator: "\n").inset(by: 2))
        }
        """
    }
}
