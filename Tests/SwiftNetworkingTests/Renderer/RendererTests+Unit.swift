import Foundation
import Testing
@testable import SwiftNetworking

extension RequestRendering {

    @Suite
    struct Unit {

        @Test
        func `concrete request defaults`() {

            let req = ConcreteRequest()

            #expect(req.method == .get)
            #expect(req.url == nil)
            #expect(req.headers == nil)
            #expect(req.path == nil)
            #expect(req.query == nil)
            #expect(req.timeoutInterval == nil)
            #expect(req.cachePolicy == nil)
            #expect(req.body == nil)
        }

        @Test
        func `primative request renders stored base url node`() throws {

            let baseURL = BaseURL(
                scheme: "https",
                host: "example.com"
            )
            let node = RequestNode.baseURL(nil, baseURL)
            let result = try Renderer()
                .buildRequest(from: PrimativeRequest(node)._render())

            #expect(result.url == baseURL)
        }

        @Test
        func `primative request renders method node`() throws {

            let node = RequestNode.method(.baseURL(nil, nil), .post)
            let result = try Renderer()
                .buildRequest(from: PrimativeRequest(node)._render())

            #expect(result.method == .post)
        }

        @Test
        func `id modifier renders identifier`() throws {

            let node = Renderer().render(
                Endpoint().id("fetch-user"),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.id == "fetch-user")
        }

        @Test
        func `absent id renders nil`() throws {

            let node = Renderer().render(
                Endpoint(),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.id == nil)
        }

        @Test
        func `last id wins`() throws {

            let node = Renderer().render(
                Endpoint().id("first").id("second"),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.id == "second")
        }

        // MARK: - Modifier descriptions

        @Test
        func `base url modifier description`() {
            let baseURL = BaseURL(scheme: "https", host: "api.example.com")
            #expect(BaseURLModifier(baseURL).description.contains("BaseURLModifier"))
        }

        @Test
        func `base url modifier nil description`() {
            #expect(BaseURLModifier(nil).description.contains("BaseURLModifier"))
        }

        @Test
        func `method modifier description`() {
            #expect(MethodModifier(.post).description.contains("MethodModifier"))
        }

        @Test
        func `header modifier description`() {
            let headers: Headers = [.accept: "application/json"]
            let desc = HeaderModifier(headers).description
            #expect(desc.contains("HeaderModifier"))
        }

        @Test
        func `path modifier description`() {
            let path: Path = "users/profile"
            let desc = PathModifier(path).description
            #expect(desc.contains("PathModifier"))
        }

        @Test
        func `query modifier description`() {
            let query = Query()
            let desc = QueryModifier(query).description
            #expect(desc.contains("QueryModifier"))
        }

        @Test
        func `cache policy modifier description`() {
            let desc = CachePolicyModifier(.reloadIgnoringLocalCacheData).description
            #expect(desc.contains("CachePolicyModifier"))
        }

        @Test
        func `identifier modifier description`() {
            let desc = IdentifierModifier("fetch-user").description
            #expect(desc.contains("IdentifierModifier"))
        }

        @Test
        func `timeout modifier description`() {
            let desc = TimeoutModifier(.seconds(30)).description
            #expect(desc.contains("TimeoutModifier"))
        }

        @Test
        func `redirect policy modifier description`() {
            let desc = RedirectPolicyModifier(.dontFollow).description
            #expect(desc.contains("RedirectPolicyModifier"))
        }

        @Test
        func `resource timeout modifier description`() {
            let desc = ResourceTimeoutModifier(.seconds(60)).description
            #expect(desc.contains("ResourceTimeoutModifier"))
        }

        @Test
        func `request modifier content description`() throws {
            let node = Renderer().render(Endpoint().path("test"), configuration: .init())
            let content = RequestModifierContent(node)
            #expect(content.description.contains("path(test)"))
        }

        @Test
        func `request modifier content decoder`() throws {
            let node = Renderer().render(Endpoint(), configuration: .init())
            let content = RequestModifierContent(node)
            #expect(content.decoder.description == "DataResponse")
        }

        // MARK: - RequestNode description

        @Test
        func `request node description covers all cases`() throws {

            let nodes: [RequestNode] = [
                .method(.baseURL(nil, nil), .post),
                .headers(.baseURL(nil, nil), [.accept: "application/json"]),
                .query(.baseURL(nil, nil), Query()),
                .timeout(.baseURL(nil, nil), .seconds(30)),
                .resourceTimeout(.baseURL(nil, nil), .seconds(60)),
                .body(.baseURL(nil, nil), { nil }),
                .upload(.baseURL(nil, nil), .data(Data())),
                .cachePolicy(.baseURL(nil, nil), .reloadIgnoringLocalCacheData),
                .redirectPolicy(.baseURL(nil, nil), .dontFollow),
                .identifier(.baseURL(nil, nil), "fetch-user")
            ]

            for node in nodes {
                #expect(!node.description.isEmpty)
            }
        }

        // MARK: - UploadBody / RequestBody descriptions

        @Test
        func `upload body data description`() {
            #expect(UploadBody.data(Data([0x01, 0x02])).description == "data(2 bytes)")
        }

        @Test
        func `upload body file description`() {
            let url = URL(fileURLWithPath: "/tmp/upload.bin")
            #expect(UploadBody.file(url).description.contains("file("))
        }

        @Test
        func `request body inline description`() {
            #expect(RequestBody.inline(Data([0x01])).description == "inline(1 bytes)")
        }

        @Test
        func `request body upload description`() {
            let desc = RequestBody.upload(.data(Data())).description
            #expect(desc.contains("upload("))
        }

        // MARK: - WebSocketMessage description

        @Test
        func `websocket message text description`() {
            #expect(WebSocketMessage.text("hello").description == "text(hello)")
        }

        @Test
        func `websocket message data description`() {
            #expect(WebSocketMessage.data(Data([0x01, 0x02])).description == "data(2 bytes)")
        }

        // MARK: - Configuration propagation

        @Test
        func `configuration is propagated into body during render`() throws {

            var config = ConfigurationValues()
            config.rendererTestPath = "configured-path"
            let result = try build(
                RendererConfigCapturingRequest(),
                configuration: config
            )

            #expect(result.path?.pathComponents == ["configured-path"])
        }
    }
}
