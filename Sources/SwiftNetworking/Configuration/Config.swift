
/// A property wrapper that reads a value from the current ``ConfigurationValues`` at call time.
///
/// Use `@Config` inside ``ResponseModifier``, ``BodyContent``, and ``BodyModifier``
/// implementations to access the configuration injected by the ``Client``:
///
/// ```swift
/// struct DecodingResponseModifier<Output: Decodable>: ResponseModifier {
///     @Config(\.jsonDecoder) var decoder
///
///     func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<Output> {
///         do {
///             let value = try decoder.decode(Output.self, from: response.content)
///             return Response(
///                 statusCode: response.statusCode,
///                 headers: response.headers,
///                 content: value
///             )
///         } catch {
///             throw .unknown(error)
///         }
///     }
/// }
/// ```
///
/// - Note: The value is read from the task-local configuration at the point the wrapped property
///   is accessed, not when the property wrapper is initialised.
///
/// - SeeAlso: ``ConfigurationValues``, ``ConfigurationKey``
@propertyWrapper
public struct Config<WrappedValue> {

    // MARK: - Properties
    private let keyPath: KeyPath<ConfigurationValues, WrappedValue>

    /// The configuration value at the current key path.
    public var wrappedValue: WrappedValue {
        ConfigurationStorage.current[keyPath: keyPath]
    }

    // MARK: - Initializer

    /// Creates a `@Config` property wrapper bound to the given key path.
    ///
    /// - Parameter keyPath: A key path into ``ConfigurationValues`` for the value to read.
    public init(_ keyPath: KeyPath<ConfigurationValues, WrappedValue>) {
        self.keyPath = keyPath
    }
}
