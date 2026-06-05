import Foundation
import Testing
@testable import SwiftNetworking

// MARK: - assertRequest

func assertRequest(
    configuration: ConfigurationValues = .init(),
    sourceLocation: SourceLocation = #_sourceLocation,
    request buildRequest: () -> some Request,
    expected build: (inout RequestSnapshot) throws -> Void = { _ in }
) throws {

    let renderer = Renderer()
    let request = buildRequest()

    var snapshot = RequestSnapshot()
    try build(&snapshot)

    var url: BaseURL?
    var method: SwiftNetworking.Method = .get
    var headers: Headers?
    var path: Path?
    var query: Query?
    var timeoutInterval: Duration?
    var cachePolicy: CachePolicy?
    var body: Data?

    try ConfigurationStorage.$current.withValue(configuration) {
        let node = renderer.render(
            request,
            configuration: configuration
        )
        let actual = try renderer.buildRequest(from: node)
        url = actual.url
        method = actual.method
        headers = actual.headers
        path = actual.path
        query = actual.query
        timeoutInterval = actual.timeoutInterval
        cachePolicy = actual.cachePolicy

        if case let .inline(data) = actual.body {
            body = data
        }
    }

    #expect(url == snapshot.url, sourceLocation: sourceLocation)
    #expect(method == snapshot.method, sourceLocation: sourceLocation)
    #expect(headers == snapshot.headers, sourceLocation: sourceLocation)
    #expect(path == snapshot.path, sourceLocation: sourceLocation)
    assertQueryEqual(
        query,
        snapshot.query,
        sourceLocation: sourceLocation
    )
    #expect(timeoutInterval == snapshot.timeoutInterval, sourceLocation: sourceLocation)
    #expect(cachePolicy == snapshot.cachePolicy, sourceLocation: sourceLocation)
    snapshot.body.verify(
        body,
        sourceLocation: sourceLocation
    )
}

// MARK: - Assert header

// Query equality is order-insensitive (URL query parameters have no defined order).
private func assertQueryEqual(
    _ actual: Query?,
    _ expected: Query?,
    sourceLocation: SourceLocation
) {

    let actualSet = actual.map { Set($0.queryItems) }
    let expectedSet = expected.map { Set($0.queryItems) }
    #expect(actualSet == expectedSet, sourceLocation: sourceLocation)
}
