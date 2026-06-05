import Foundation

@usableFromInline
indirect enum RequestNode {

    // MARK: - Cases
    case baseURL(RequestNode?, BaseURL?)
    case method(RequestNode, Method)
    case headers(RequestNode, Headers)
    case path(RequestNode, Path)
    case query(RequestNode, Query)
    case timeout(RequestNode, Duration)
    case resourceTimeout(RequestNode, Duration)
    case body(RequestNode, () throws(SwiftNetworkingError) -> Data?)
    case upload(RequestNode, UploadBody)
    case cachePolicy(RequestNode, CachePolicy)
    case redirectPolicy(RequestNode, RedirectPolicy)
    case identifier(RequestNode, String)
}

// MARK: - Custom string convertible
extension RequestNode: CustomStringConvertible {

    @usableFromInline
    var description: String {

        switch self {
        case let .baseURL(child, baseURL):
            describe(
                "baseURL(\(baseURL?.description ?? "nil"))",
                child: child
            )
        case let .method(child, method):
            describe(
                "method(\(method))",
                child: child
            )
        case let .headers(child, headers):
            describe(
                "headers(\(headers))",
                child: child
            )
        case let .path(child, path):
            describe(
                "path(\(path))",
                child: child
            )
        case let .query(child, query):
            describe(
                "query(\(query))",
                child: child
            )
        case let .timeout(child, timeout):
            describe(
                "timeout(\(timeout))",
                child: child
            )
        case let .resourceTimeout(child, resourceTimeout):
            describe(
                "resourceTimeout(\(resourceTimeout))",
                child: child
            )
        case let .body(child, _):
            describe(
                "body(<closure>)",
                child: child
            )
        case let .upload(child, uploadBody):
            describe(
                "upload(\(uploadBody))",
                child: child
            )
        case let .cachePolicy(child, cachePolicy):
            describe(
                "cachePolicy(\(cachePolicy))",
                child: child
            )
        case let .redirectPolicy(child, redirectPolicy):
            describe(
                "redirectPolicy(\(redirectPolicy))",
                child: child
            )
        case let .identifier(child, id):
            describe(
                "id(\(id))",
                child: child
            )
        }
    }

    private func describe(
        _ label: String,
        child: RequestNode?
    ) -> String {
        guard let child else { return label }
        return "\(label)\n\(child.description.inset(by: 1))"
    }

    private func describe(
        _ label: String,
        child: RequestNode
    ) -> String {
        "\(label)\n\(child.description.inset(by: 1))"
    }
}
