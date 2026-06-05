import Testing
@testable import SwiftNetworking

extension Configuration.Unit {

    @Suite
    struct DirectModifier {

        @Test
        func `modifier propagates via direct render`() throws {

            let modifier = ConfigurationWritingModifier(
                Configuration.ConfigTestStringKey.self,
                "from-modifier"
            )
            let modified = ModifiedRequest(
                content: Configuration.ConfigCapturingRequest(),
                modifier: modifier
            )
            let result = try Renderer()
                .buildRequest(from: modified._render())

            #expect(result.path?.pathComponents == ["from-modifier"])
        }

        @Test
        func `modifier key path variant via direct render`() throws {

            let modifier = ConfigurationWritingModifier(
                \.configTestString,
                "from-keypath-modifier"
            )
            let modified = ModifiedRequest(
                content: Configuration.ConfigCapturingRequest(),
                modifier: modifier
            )
            let result = try Renderer()
                .buildRequest(from: modified._render())

            #expect(result.path?.pathComponents == ["from-keypath-modifier"])
        }

        @Test
        func `inner modifier reaches nested request via direct render`() throws {

            let outerModifier = ConfigurationWritingModifier(
                Configuration.ConfigTestStringKey.self,
                "outer"
            )
            let innerModifier = ConfigurationWritingModifier(
                Configuration.ConfigTestStringKey.self,
                "inner"
            )
            let innerModified = ModifiedRequest(
                content: Configuration.ConfigCapturingRequest(),
                modifier: innerModifier
            )
            let outerModified = ModifiedRequest(
                content: innerModified,
                modifier: outerModifier
            )
            let result = try Renderer()
                .buildRequest(from: outerModified._render())

            #expect(result.path?.pathComponents == ["inner"])
        }

        @Test
        func `modifier content render returns node`() throws {

            let baseURL = BaseURL(
                scheme: "https",
                host: "example.com"
            )
            let node = RequestNode.baseURL(nil, baseURL)
            let content = RequestModifierContent(node)
            let result = try Renderer()
                .buildRequest(from: content._render())

            #expect(result.url == baseURL)
        }
    }
}
