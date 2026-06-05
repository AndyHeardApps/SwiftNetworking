import Foundation
@testable import SwiftNetworking

func decode<Modifier: ResponseModifier>(
    _ decoder: Modifier,
    data: Data,
    statusCode: StatusCode = .ok,
    headers: Headers = [:],
    configuration: ConfigurationValues = .init()
) throws -> Response<Modifier.Output> where Modifier.Input == Data {

    try ConfigurationStorage.$current.withValue(configuration) {
        let response = Response(
            statusCode: statusCode,
            headers: headers,
            content: data
        )
        return try decoder.modify(response)
    }
}

func buildDecoder<RequestType: Request>(
    _ request: consuming RequestType,
    configuration: ConfigurationValues = .init()
) throws -> RequestType.Decoder {

    try Renderer()
        .renderRequest(
            request,
            configuration: configuration
        )
        .decoder
}
