import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Language tag` {

        @Test
        func `without weight`() {

            let tag = LanguageTag("en")

            #expect(tag.rawValue == "en")
            #expect(tag.weighting == nil)
            #expect(tag.description == "en")
        }

        @Test
        func `with weight`() {

            let tag = LanguageTag(
                "en",
                weighting: 0.9
            )

            #expect(tag.rawValue == "en")
            #expect(tag.weighting == 0.9)
            #expect(tag.description.hasPrefix("en;q="))
        }

        @Test
        func `weight clamped to zero one`() {

            let overMax = LanguageTag(
                "en",
                weighting: 1.5
            )
            let underMin = LanguageTag(
                "en",
                weighting: -0.5
            )

            #expect(overMax.weighting == 1.0)
            #expect(underMin.weighting == 0.0)
        }

        @Test
        func `string literal init`() {

            let tag: LanguageTag = "fr"

            #expect(tag.rawValue == "fr")
            #expect(tag.weighting == nil)
        }

        @Test
        func `static english presets`() {

            #expect(LanguageTag.english.rawValue == "en")
            #expect(LanguageTag.englishUS.rawValue == "en-US")
            #expect(LanguageTag.englishGB.rawValue == "en-GB")
        }

        @Test
        func `static english with weighting`() {

            let tag = LanguageTag.english(weighting: 0.8)

            #expect(tag.rawValue == "en")
            #expect(tag.weighting == 0.8)
        }

        @Test
        func `english us with weighting`() {

            let tag = LanguageTag.englishUS(weighting: 0.7)

            #expect(tag.rawValue == "en-US")
            #expect(tag.weighting == 0.7)
        }

        @Test
        func `english gb with weighting`() {

            let tag = LanguageTag.englishGB(weighting: 0.5)

            #expect(tag.rawValue == "en-GB")
            #expect(tag.weighting == 0.5)
        }
    }
}
