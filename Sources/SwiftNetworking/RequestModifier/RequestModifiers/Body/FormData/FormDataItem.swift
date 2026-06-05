import Foundation

extension FormData {

    /// A single part in a `multipart/form-data` body.
    ///
    /// Each item carries `Content-Disposition` and `Content-Type` headers plus a lazily
    /// serialised payload. Choose the initializer that matches your data:
    ///
    /// - ``init(name:_:)`` — plain-text field (`text/plain; charset=UTF-8`)
    /// - ``init(name:fileURL:mimeType:fileName:)`` — file attachment read from disk
    /// - ``init(name:data:mimeType:fileName:)`` — file attachment from in-memory `Data`
    /// - ``init(name:content:)-3bblj`` — `Encodable` value encoded as JSON
    /// - ``init(name:content:)-2igg3`` — `[String: Any]` dictionary encoded as JSON
    /// - ``init(name:content:)-3h3t9`` — `[Any]` array encoded as JSON
    ///
    /// - SeeAlso: ``FormData``, ``FormDataItemRepresentable``
    public struct Item: CustomStringConvertible {

        // MARK: - Properties
        public let headers: Headers
        private let _data: () throws(SwiftNetworkingError) -> Data?
        public let description: String

        // MARK: - Initializers
        init(_ item: some FormDataItemRepresentable) {

            self.headers = item.headers
            self._data = item.data
            self.description = (item as? any CustomStringConvertible)?.description ??
            Self.description(
                headers: item.headers,
                contentDescription: "<Could not fetch description>"
            )
        }
        
        /// Creates a plain-text form field.
        ///
        /// Sets `Content-Type: text/plain; charset=UTF-8` and uses UTF-8 encoding for the value.
        ///
        /// ```swift
        /// FormData.Item(name: "username", "alice")
        /// ```
        ///
        /// - Parameters:
        ///   - name: The `name` parameter in the `Content-Disposition` header.
        ///   - text: The UTF-8 string value for this field.
        public init(
            name: String,
            _ text: String
        ) {

            let contentDisposition = "form-data; name=\"\(name.quotedForContentDisposition)\""
            self.headers = Headers {
                Headers.Header(
                    key: .contentDisposition,
                    value: contentDisposition
                )
                Headers.Header(
                    key: .contentType,
                    value: "text/plain; charset=UTF-8"
                )
            }
            
            self._data = {
                Data(text.utf8)
            }
            
            self.description = Self.description(
                headers: headers,
                contentDescription: text
            )
        }
        
        /// Creates a file-attachment part by reading from a file URL.
        ///
        /// The file is read lazily when the request body is serialised. Non-ASCII characters
        /// in the filename are RFC 5987-encoded for correct handling across servers.
        ///
        /// - Parameters:
        ///   - name: The `name` parameter in the `Content-Disposition` header.
        ///   - fileURL: A `file://` URL pointing to the file on disk.
        ///   - mimeType: The MIME type to declare. Defaults to `application/octet-stream` when `nil`.
        ///   - fileName: The filename to send. Defaults to `fileURL.lastPathComponent` when `nil`.
        public init(
            name: String,
            fileURL: URL,
            mimeType: ContentType? = nil,
            fileName: String? = nil
        ) {

            let contentDisposition = "form-data; name=\"\(name.quotedForContentDisposition)\"" +
            (fileName ?? fileURL.lastPathComponent).rfc5987ContentDispositionFilename
            self.headers = Headers {
                Headers.Header(
                    key: .contentDisposition,
                    value: contentDisposition
                )
                Headers.Header(
                    key: .contentType,
                    value: (mimeType ?? .octetStream).rawValue
                )
            }

            self._data = { () throws(SwiftNetworkingError) -> Data in
                do {
                    return try Data(contentsOf: fileURL)
                } catch {
                    throw .encoding(.fileReadFailed(fileURL, error))
                }
            }
            
            self.description = Self.description(
                headers: headers,
                contentDescription: """
                fileURL: \(fileURL.absoluteString)
                """
            )
        }
        
        /// Creates a file-attachment part from in-memory `Data`.
        ///
        /// Use this when the file content is already loaded. For large files prefer
        /// ``init(name:fileURL:mimeType:fileName:)`` to avoid holding the full payload in memory.
        ///
        /// - Parameters:
        ///   - name: The `name` parameter in the `Content-Disposition` header.
        ///   - data: The raw bytes to attach.
        ///   - mimeType: The MIME type to declare. Defaults to `application/octet-stream` when `nil`.
        ///   - fileName: An optional filename to include in the `Content-Disposition` header.
        public init(
            name: String,
            data: Data,
            mimeType: ContentType? = nil,
            fileName: String? = nil
        ) {

            var contentDisposition = "form-data; name=\"\(name.quotedForContentDisposition)\""

            if let fileName {
                contentDisposition += fileName.rfc5987ContentDispositionFilename
            }

            self.headers = Headers {
                Headers.Header(
                    key: .contentDisposition,
                    value: contentDisposition
                )
                Headers.Header(
                    key: .contentType,
                    value: (mimeType ?? .octetStream).rawValue
                )
            }

            self._data = {
                data
            }
            
            self.description = Self.description(
                headers: headers,
                contentDescription: """
                data: \(data.count) bytes
                """
            )
        }
        
        /// Creates a form field by encoding an `Encodable` value as JSON.
        ///
        /// Uses the ``ConfigurationValues/jsonEncoder`` configured on the client.
        /// Sets `Content-Type: application/json` for this part.
        ///
        /// - Parameters:
        ///   - name: The `name` parameter in the `Content-Disposition` header.
        ///   - content: An `Encodable` value to serialise as the part's JSON body.
        public init(
            name: String,
            content: some Encodable
        ) {

            let contentDisposition = "form-data; name=\"\(name.quotedForContentDisposition)\""
            self.headers = Headers {
                Headers.Header(
                    key: .contentDisposition,
                    value: contentDisposition
                )
                Headers.Header(
                    key: .contentType,
                    value: ContentType.json.rawValue
                )
            }
            
            self._data = { () throws(SwiftNetworkingError) -> Data in
                do {
                    @Config(\.jsonEncoder) var jsonEncoder
                    return try jsonEncoder.encode(content)
                } catch let error as EncodingError {
                    throw SwiftNetworkingError.encoding(.swiftEncodingError(error))
                } catch let error {
                    throw SwiftNetworkingError.unknown(error)
                }
            }
            
            self.description = Self.description(
                headers: headers,
                contentDescription: String(describing: content)
            )
        }
        
        /// Creates a form field by serialising a `[String: Any]` dictionary as JSON.
        ///
        /// Sets `Content-Type: application/json` for this part.
        ///
        /// - Parameters:
        ///   - name: The `name` parameter in the `Content-Disposition` header.
        ///   - content: A JSON-compatible dictionary. Must pass `JSONSerialization.isValidJSONObject(_:)`.
        public init(
            name: String,
            content: [String : Any]
        ) {

            let contentDisposition = "form-data; name=\"\(name.quotedForContentDisposition)\""
            self.headers = Headers {
                Headers.Header(
                    key: .contentDisposition,
                    value: contentDisposition
                )
                Headers.Header(
                    key: .contentType,
                    value: ContentType.json.rawValue
                )
            }
            
            self._data = { () throws(SwiftNetworkingError) -> Data in
                guard JSONSerialization.isValidJSONObject(content) else {
                    throw .encoding(.invalidJSONObject(String(describing: content)))
                }

                do {
                    @Config(\.jsonEncodingOptions) var jsonEncodingOptions
                    return try JSONSerialization.data(
                        withJSONObject: content,
                        options: jsonEncodingOptions
                    )
                } catch {
                    throw .encoding(
                        .jsonSerializationFailed(
                            String(describing: content),
                            error
                        )
                    )
                }
            }
            
            self.description = Self.description(
                headers: headers,
                contentDescription: String(describing: content)
            )
        }
        
        /// Creates a form field by serialising a `[Any]` array as JSON.
        ///
        /// Sets `Content-Type: application/json` for this part.
        ///
        /// - Parameters:
        ///   - name: The `name` parameter in the `Content-Disposition` header.
        ///   - content: A JSON-compatible array. Must pass `JSONSerialization.isValidJSONObject(_:)`.
        public init(
            name: String,
            content: [Any]
        ) {

            let contentDisposition = "form-data; name=\"\(name.quotedForContentDisposition)\""
            self.headers = Headers {
                Headers.Header(
                    key: .contentDisposition,
                    value: contentDisposition
                )
                Headers.Header(
                    key: .contentType,
                    value: ContentType.json.rawValue
                )
            }
            
            self._data = { () throws(SwiftNetworkingError) -> Data in
                guard JSONSerialization.isValidJSONObject(content) else {
                    throw .encoding(.invalidJSONObject(String(describing: content)))
                }

                do {
                    @Config(\.jsonEncodingOptions) var jsonEncodingOptions
                    return try JSONSerialization.data(
                        withJSONObject: content,
                        options: jsonEncodingOptions
                    )
                } catch {
                    throw .encoding(
                        .jsonSerializationFailed(
                            String(describing: content),
                            error
                        )
                    )
                }
            }
            
            self.description = Self.description(
                headers: headers,
                contentDescription: String(describing: content)
            )
        }
    }
}

// MARK: - Form data item representable
extension FormData.Item: FormDataItemRepresentable {

    consuming public func data() throws(SwiftNetworkingError) -> Data? {
        try _data()
    }
}

// MARK: - Custom string convertible helper
extension FormData.Item {
    
    private static func description(
        headers: Headers,
        contentDescription: String
    ) -> String {

        """
        Form Data Item {
            Headers {
        \(headers.description.inset(by: 2))
            }
            Content {
        \(contentDescription.inset(by: 2))
            }
        }
        """
    }
}

// MARK: - Content-Disposition helpers
private extension String {

    var quotedForContentDisposition: String {
        replacingOccurrences(
            of: "\\",
            with: "\\\\"
        )
        .replacingOccurrences(
            of: "\"",
            with: "\\\""
        )
    }

    var rfc5987ContentDispositionFilename: String {

        if unicodeScalars.allSatisfy(\.isASCII) {
            return "; filename=\"\(quotedForContentDisposition)\""
        }

        let encoded = addingPercentEncoding(withAllowedCharacters: .rfc5987AttrChars) ?? self
        let asciiName = String(
            unicodeScalars.map {
                $0.isASCII ? Character($0) : Character("_")
            }
        )
        let escapedAscii = asciiName.quotedForContentDisposition
        
        return "; filename=\"\(escapedAscii)\"; filename*=UTF-8''\(encoded)"
    }
}

// MARK: - Character set
private extension CharacterSet {

    // RFC 5987 attr-char set: ALPHA / DIGIT / "!" / "#" / "$" / "&" / "+" / "-" / "." / "^" / "_" / "`" / "|" / "~"
    static let rfc5987AttrChars = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!#$&+-.^_`|~"
    )
}
