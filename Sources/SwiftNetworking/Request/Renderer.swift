import Foundation

@usableFromInline
struct Renderer {}

extension Renderer {

    func renderRequest<Input: Request>(
        _ request: consuming Input,
        configuration: consuming ConfigurationValues
    ) throws(SwiftNetworkingError) -> RenderedRequest<Input.Decoder> {

        let decoder = request.decoder
        let configuration = consume configuration
        let node = render(
            consume request,
            configuration: configuration
        )
        let concreteRequest = applyingDefaults(
            try buildRequest(from: node),
            configuration: configuration
        )
        return RenderedRequest(
            concreteRequest: concreteRequest,
            decoder: decoder
        )
    }

    func prepare<Input: Request>(
        _ request: consuming Input,
        configuration: consuming ConfigurationValues
    ) throws(SwiftNetworkingError) -> (PreparedRequest, Input.Decoder, PreferenceValues) {

        let decoder = request.decoder
        let configuration = consume configuration
        let sink = PreferenceSink()
        let node = render(
            consume request,
            configuration: configuration,
            preferences: sink
        )
        let concreteRequest = applyingDefaults(
            try buildRequest(from: node),
            configuration: configuration
        )
        return (PreparedRequest(concreteRequest), decoder, sink.values)
    }
}

// MARK: - Client-level defaults
extension Renderer {

    func applyingDefaults(
        _ request: consuming ConcreteRequest,
        configuration: borrowing ConfigurationValues
    ) -> ConcreteRequest {

        var request = consume request
        request.url = request.url ?? configuration.baseURL
        request.timeoutInterval = request.timeoutInterval ?? configuration.timeout
        request.cachePolicy = request.cachePolicy ?? configuration.cachePolicy
        request.redirectPolicy = request.redirectPolicy ?? configuration.redirectPolicy
        request.resourceTimeout = request.resourceTimeout ?? configuration.resourceTimeout
        request.headers = Self.merged(
            configuration.headers,
            request.headers
        )
        request.query = Self.merged(
            configuration.query,
            request.query
        )
        return request
    }

    private static func merged(
        _ base: Headers?,
        _ request: Headers?
    ) -> Headers? {

        switch (base, request) {
        case (nil, nil): nil
        case let (base?, nil): base
        case let (nil, request?): request
        case let (base?, request?): base + request
        }
    }

    private static func merged(
        _ base: Query?,
        _ request: Query?
    ) -> Query? {

        switch (base, request) {
        case (nil, nil): nil
        case let (base?, nil): base
        case let (nil, request?): request
        case let (base?, request?): base + request
        }
    }
}

// MARK: - Graph rendering
extension Renderer {

    @inlinable
    func render(
        _ request: consuming some Request,
        configuration: consuming ConfigurationValues
    ) -> RequestNode {

        let request = consume request
        let configuration = consume configuration
        return ConfigurationStorage.withValue(configuration) {
            request._render()
        }
    }

    @inlinable
    func render(
        _ request: consuming some Request,
        configuration: consuming ConfigurationValues,
        preferences sink: PreferenceSink
    ) -> RequestNode {

        let request = consume request
        let configuration = consume configuration
        return PreferenceStorage.withValue(sink) {
            ConfigurationStorage.withValue(configuration) {
                request._render()
            }
        }
    }
}

// MARK: - Concrete request
extension Renderer {
    
    func buildRequest(from node: consuming RequestNode) throws(SwiftNetworkingError) -> ConcreteRequest {

        switch node {
        case let .baseURL(child, baseURL):
            guard let child else {
                return ConcreteRequest(url: baseURL)
            }

            var request = try buildRequest(from: child)
            request.url = baseURL
            return request
            
        case let .method(child, method):
            var request = try buildRequest(from: child)
            request.method = method
            return request
            
        case let .headers(child, headers):
            var request = try buildRequest(from: child)

            if let requestHeaders = request.headers {
                request.headers = requestHeaders + headers
            } else {
                request.headers = headers
            }

            return request
            
        case let .path(child, path):
            var request = try buildRequest(from: child)

            if let requestPath = request.path {
                request.path = requestPath + path
            } else {
                request.path = path
            }

            return request
            
        case let .query(child, query):
            var request = try buildRequest(from: child)

            if let requestQuery = request.query {
                request.query = requestQuery + query
            } else {
                request.query = query
            }

            return request
            
        case let .timeout(child, timeoutInterval):
            var request = try buildRequest(from: child)
            request.timeoutInterval = timeoutInterval
            return request

        case let .resourceTimeout(child, resourceTimeout):
            var request = try buildRequest(from: child)
            request.resourceTimeout = resourceTimeout
            return request

        case let .body(child, body):
            var request = try buildRequest(from: child)
            request.body = try body().map(RequestBody.inline)
            return request

        case let .upload(child, uploadBody):
            var request = try buildRequest(from: child)
            request.body = .upload(uploadBody)
            return request

        case let .cachePolicy(child, cachePolicy):
            var request = try buildRequest(from: child)
            request.cachePolicy = cachePolicy
            return request

        case let .redirectPolicy(child, redirectPolicy):
            var request = try buildRequest(from: child)
            request.redirectPolicy = redirectPolicy
            return request

        case let .identifier(child, id):
            var request = try buildRequest(from: child)
            request.id = id
            return request

        }
    }
}

// MARK: - Rendered request
struct RenderedRequest<Decoder: ResponseModifier>: ~Copyable where Decoder.Input == Data {

    // Properties
    let concreteRequest: ConcreteRequest
    let decoder: Decoder

    // Initializer
    init(
        concreteRequest: consuming ConcreteRequest,
        decoder: consuming Decoder
    ) {
        self.concreteRequest = concreteRequest
        self.decoder = decoder
    }
}

// MARK: - Description
extension RenderedRequest {

    var description: String {

        """
        RenderedRequest {
        \(concreteRequest.description.inset(by: 1))
        }
        """
    }
}
