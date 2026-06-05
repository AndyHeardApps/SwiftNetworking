import Foundation
import OrderedCollections

/// An ordered collection of HTTP header fields.
///
/// `Headers` preserves insertion order and merges fields with the same key,
/// combining their values into a single ``Header``. Use it anywhere headers
/// are needed: on individual requests, as a client-level default, or as
/// operands for the `+` operator.
///
/// There are several construction paths:
///
/// ```swift
/// // @HeaderBuilder closure (preferred for request DSL)
/// Endpoint()
///     .headers {
///         Headers()
///             .contentType(.json)
///             .accept(.json)
///             .authorization(.bearer(token: token))
///     }
///
/// // Dictionary literal
/// let headers: Headers = [.userAgent: "MyApp/1.0"]
/// ```
///
/// - SeeAlso: ``Headers/Header``, ``Headers/Key``, ``HeaderRepresentable``, ``Request/headers(_:)-3e7p1``
public struct Headers: Hashable, Sendable, HeaderRepresentable {

    // MARK: - Properties
    private var _headers: OrderedDictionary<Key, Header>

    // MARK: - Initializers

    /// Creates an empty `Headers` collection.
    public init()  {
        self._headers = [:]
    }

    /// Creates a `Headers` collection from a sequence of ``Header`` values.
    ///
    /// Fields with the same key are merged, combining their values.
    ///
    /// - Parameter headers: The header fields to include.
    public init(_ headers: some Sequence<Header>) {
        self.init(combining: headers)
    }

    /// Creates a `Headers` collection using a ``HeaderBuilder`` closure.
    ///
    /// - Parameter headers: A result builder that produces the headers.
    public init(@HeaderBuilder _ headers: () -> Headers) {
        self = headers()
    }

    init(_ headers: OrderedDictionary<Key, Header>) {
        self._headers = headers
    }

    init(combining allHeaderItems: some Sequence<Header>) {

        var headerItems: OrderedDictionary<Key, Header> = [:]

        for headerItem in allHeaderItems {
            var existingHeaderItem = headerItems[headerItem.key, default: Header(headerItem.key)]

            if !headerItem.values.isEmpty {
                existingHeaderItem = Header(
                    key: existingHeaderItem.key,
                    values: existingHeaderItem.values + headerItem.values
                )
            }

            headerItems[existingHeaderItem.key] = existingHeaderItem
        }

        self.init(headerItems)
    }
}

// MARK: - Expressible by dictionary literal
extension Headers: ExpressibleByDictionaryLiteral {

    /// Creates a `Headers` collection from a dictionary literal using typed ``Headers/Key`` keys.
    ///
    /// - Parameter elements: Key-value pairs.
    public init(dictionaryLiteral elements: (Key, any CustomStringConvertible)...) {

        self._headers = elements
            .reduce(into: OrderedDictionary<Key, Header>()) { partialResult, element in
                partialResult[element.0, default: Header(element.0)]
                    .append(element.1.description)
            }
    }

    /// Creates a `Headers` collection from a dictionary literal using raw string keys.
    ///
    /// - Parameter elements: Key-value pairs. Keys are normalised to title case.
    public init(dictionaryLiteral elements: (any StringProtocol, any CustomStringConvertible)...) {

        self._headers = elements
            .reduce(into: OrderedDictionary<Key, Header>()) { partialResult, element in
                partialResult[Key(element.0), default: Header(Key(element.0))]
                    .append(element.1.description)
            }
    }
}

// MARK: - Expressible by array literal
extension Headers: ExpressibleByArrayLiteral {

    /// Creates a `Headers` collection from an array literal of key-value tuples.
    ///
    /// - Parameter elements: Tuples of `(Headers.Key, CustomStringConvertible)`.
    public init(arrayLiteral elements: (Key, any CustomStringConvertible)...) {

        self._headers = elements
            .reduce(into: OrderedDictionary<Key, Header>()) { partialResult, element in
                partialResult[element.0, default: Header(element.0)]
                    .append(element.1.description)
            }
    }
}

// MARK: - Custom string convertible
extension Headers: CustomStringConvertible {

    /// A multi-line debug description of all header fields.
    public var description: String {

        guard !_headers.isEmpty else {
            return "Headers { (empty) }"
        }

        let lines = _headers.values
            .map(\.description)
            .joined(separator: "\n")
            .inset(by: 1)
        return "Headers {\n\(lines)\n}"
    }
}

// MARK: - Header management
extension Headers {

    /// Appends `value` to the field with `key`, in place.
    ///
    /// If no field with the key exists it is created.
    ///
    /// - Parameters:
    ///   - key: The header field name.
    ///   - value: The value to append.
    public mutating func append(
        key: Key,
        value: some CustomStringConvertible
    ) {
        _headers[key, default: Header(key)]
            .append(value.description)
    }

    /// Returns a new `Headers` with `value` appended to the field with `key`.
    ///
    /// - Parameters:
    ///   - key: The header field name.
    ///   - value: The value to append.
    /// - Returns: A new `Headers` with the updated field.
    public func appending(
        key: Key,
        value: some CustomStringConvertible
    ) -> Headers {

        var headers = _headers
        headers[key, default: Header(key)]
            .append(value.description)

        return Headers(headers)
    }

    /// Appends multiple key-value pairs, in place.
    ///
    /// - Parameter newValues: A sequence of `(key: Key, value: CustomStringConvertible)` pairs.
    public mutating func append(
        values newValues: some Sequence<(key: Key, value: any CustomStringConvertible)>
    ) {

        for (key, value) in newValues {
            _headers[key, default: Header(key)]
                .append(value.description)
        }
    }

    /// Returns a new `Headers` with multiple key-value pairs appended.
    ///
    /// - Parameter newValues: A sequence of `(key: Key, value: CustomStringConvertible)` pairs.
    /// - Returns: A new `Headers` with the updated fields.
    public func appending(
        values newValues: some Sequence<(key: Key, value: any CustomStringConvertible)>
    ) -> Headers {

        var headers = _headers

        for (key, value) in newValues {
            headers[key, default: Header(key)]
                .append(value.description)
        }

        return Headers(headers)
    }

    /// Removes the field with `key`, in place.
    ///
    /// - Parameter key: The header field name to remove.
    /// - Returns: The removed field, or `nil` if the key was not present.
    @discardableResult
    public mutating func remove(key: Key) -> Header? {
        _headers.removeValue(forKey: key)
    }

    /// Returns a new `Headers` with the field for `key` removed.
    ///
    /// - Parameter key: The header field name to remove.
    /// - Returns: A new `Headers` without the specified field.
    public func removing(key: Key) -> Headers {

        var headers = _headers
        headers.removeValue(forKey: key)

        return Headers(headers)
    }

    /// Removes the fields for all specified keys, in place.
    ///
    /// - Parameter keys: The header field names to remove.
    /// - Returns: The set of removed fields.
    @discardableResult
    public mutating func remove(keys: some Sequence<Key>) -> Set<Header> {

        var removedHeaders: Set<Header> = []

        for key in keys {
            guard let existingValue = _headers.removeValue(forKey: key) else {
                continue
            }

            removedHeaders.insert(existingValue)
        }

        return removedHeaders
    }

    /// Returns a new `Headers` with the fields for all specified keys removed.
    ///
    /// - Parameter keys: The header field names to remove.
    /// - Returns: A new `Headers` without the specified fields.
    @discardableResult
    public func removing(keys: some Sequence<Key>) -> Headers {

        var headers = _headers
        headers.removeAll { key, _ in
            keys.contains(key)
        }

        return Headers(headers)
    }

    /// Returns the field for `key`, or `nil` if it is not present.
    ///
    /// - Parameter key: The header field name to look up.
    public func values(forKey key: Key) -> Header? {
        _headers[key]
    }

    /// All header fields in insertion order.
    public var headers: [Header] {
        _headers.map(\.value)
    }
}

// MARK: - Specific headers
extension Headers {

    /// Sets the `Content-Type` field, in place.
    ///
    /// - Parameter contentTypes: One or more ``ContentType`` values.
    public mutating func setContentType(_ contentTypes: ContentType...) {

        append(
            key: .contentType,
            value: contentTypes
        )
    }

    /// Returns a new `Headers` with the `Content-Type` field set.
    ///
    /// - Parameter contentTypes: One or more ``ContentType`` values.
    public func contentType(_ contentTypes: ContentType...) -> Headers {

        appending(
            key: .contentType,
            value: contentTypes
        )
    }

    /// Sets the `Accept` field, in place.
    ///
    /// - Parameter contentTypes: One or more ``ContentType`` values the client accepts.
    public mutating func setAccept(_ contentTypes: ContentType...) {

        append(
            key: .accept,
            value: contentTypes
        )
    }

    /// Returns a new `Headers` with the `Accept` field set.
    ///
    /// - Parameter contentTypes: One or more ``ContentType`` values the client accepts.
    public func accept(_ contentTypes: ContentType...) -> Headers {

        appending(
            key: .accept,
            value: contentTypes
        )
    }

    /// Sets the `Content-Encoding` field, in place.
    ///
    /// - Parameter contentEncoding: One or more ``ContentEncoding`` values.
    public mutating func setContentEncoding(_ contentEncoding: ContentEncoding...) {

        append(
            key: .contentEncoding,
            value: contentEncoding
        )
    }

    /// Returns a new `Headers` with the `Content-Encoding` field set.
    ///
    /// - Parameter contentEncoding: One or more ``ContentEncoding`` values.
    public func contentEncoding(_ contentEncoding: ContentEncoding...) -> Headers {

        appending(
            key: .contentEncoding,
            value: contentEncoding
        )
    }

    /// Sets the `Accept-Encoding` field, in place.
    ///
    /// - Parameter contentEncoding: One or more ``ContentEncoding`` values the client accepts.
    public mutating func setAcceptEncoding(_ contentEncoding: ContentEncoding...) {

        append(
            key: .acceptEncoding,
            value: contentEncoding
        )
    }

    /// Returns a new `Headers` with the `Accept-Encoding` field set.
    ///
    /// - Parameter contentEncoding: One or more ``ContentEncoding`` values the client accepts.
    public func acceptEncoding(_ contentEncoding: ContentEncoding...) -> Headers {

        appending(
            key: .acceptEncoding,
            value: contentEncoding
        )
    }

    /// Sets the `Cache-Control` field, in place.
    ///
    /// - Parameter cacheControl: A ``CacheControl`` directive.
    public mutating func setCacheControl<AssociatedValue>(_ cacheControl: CacheControl<AssociatedValue>) {

        append(
            key: .cacheControl,
            value: cacheControl
        )
    }

    /// Returns a new `Headers` with the `Cache-Control` field set.
    ///
    /// - Parameter cacheControl: A ``CacheControl`` directive.
    public func cacheControl<AssociatedValue>(_ cacheControl: CacheControl<AssociatedValue>) -> Headers {

        appending(
            key: .cacheControl,
            value: cacheControl
        )
    }

    /// Sets the `Accept-Language` field, in place.
    ///
    /// - Parameter language: One or more ``LanguageTag`` values in preference order.
    public mutating func setAcceptLanguage(_ language: LanguageTag...) {

        append(
            key: .acceptLanguage,
            value: language
        )
    }

    /// Returns a new `Headers` with the `Accept-Language` field set.
    ///
    /// - Parameter language: One or more ``LanguageTag`` values in preference order.
    public func acceptLanguage(_ language: LanguageTag...) -> Headers {

        appending(
            key: .acceptLanguage,
            value: language
        )
    }

    /// Sets the `Content-Language` field, in place.
    ///
    /// - Parameter language: One or more ``LanguageTag`` values describing the content's language.
    public mutating func setContentLanguage(_ language: LanguageTag...) {

        append(
            key: .contentLanguage,
            value: language
        )
    }

    /// Returns a new `Headers` with the `Content-Language` field set.
    ///
    /// - Parameter language: One or more ``LanguageTag`` values.
    public func contentLanguage(_ language: LanguageTag...) -> Headers {

        appending(
            key: .contentLanguage,
            value: language
        )
    }

    /// Sets the `Connection` field, in place.
    ///
    /// - Parameter connection: A ``ConnectionTag`` value.
    public mutating func setConnection(_ connection: ConnectionTag) {

        append(
            key: .connection,
            value: connection
        )
    }

    /// Returns a new `Headers` with the `Connection` field set.
    ///
    /// - Parameter connection: A ``ConnectionTag`` value.
    public func connection(_ connection: ConnectionTag) -> Headers {

        appending(
            key: .connection,
            value: connection
        )
    }

    /// Sets the `Authorization` field, in place.
    ///
    /// - Parameter authorization: An ``Authorization`` value. The credential is encoded appropriately for its scheme.
    public mutating func setAuthorization(_ authorization: Authorization) {

        append(
            key: .authorization,
            value: authorization.headerValue
        )
    }

    /// Returns a new `Headers` with the `Authorization` field set.
    ///
    /// - Parameter authorization: An ``Authorization`` value.
    public func authorization(_ authorization: Authorization) -> Headers {

        appending(
            key: .authorization,
            value: authorization.headerValue
        )
    }
}

// MARK: - Summation
extension Headers {

    /// Concatenates two header collections.
    ///
    /// Fields from `rhs` are merged into `lhs`: values for shared keys are combined.
    ///
    /// - Parameters:
    ///   - lhs: The base headers.
    ///   - rhs: A ``HeaderRepresentable`` to merge in.
    /// - Returns: A new `Headers` combining both operands.
    public static func +(
        lhs: consuming Self,
        rhs: borrowing some HeaderRepresentable
    ) -> Self {
        Headers(combining: lhs.headers + rhs.headers)
    }
}

// MARK: - Sequence
extension Headers: Sequence {

    /// An iterator over the header fields in insertion order.
    public func makeIterator() -> [Header].Iterator {
        headers.makeIterator()
    }
}
