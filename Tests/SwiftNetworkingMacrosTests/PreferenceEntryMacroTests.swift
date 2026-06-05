import MacroTesting
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing
@testable import SwiftNetworkingMacros

@Suite(
    .macros(
        ["PreferenceEntry": PreferenceEntryMacro.self],
        record: .missing
    )
)
struct `PreferenceEntry Tests` {}

extension `PreferenceEntry Tests` {

    @Test
    func `basic string expansion`() {

        assertMacro {
            """
            extension PreferenceValues {
                @PreferenceEntry var key: String = "default"
            }
            """
        } expansion: {
            """
            extension PreferenceValues {
                var key: String {
                    get {
                        self[__PreferenceEntryKey_key.self]
                    }
                    set {
                        self[__PreferenceEntryKey_key.self] = newValue
                    }
                }

                fileprivate enum __PreferenceEntryKey_key: PreferenceKey {
                    fileprivate static let defaultValue: String = "default"
                }
            }
            """
        }
    }

    @Test
    func `optional type`() {

        assertMacro {
            """
            extension PreferenceValues {
                @PreferenceEntry var count: Int? = nil
            }
            """
        } expansion: {
            """
            extension PreferenceValues {
                var count: Int? {
                    get {
                        self[__PreferenceEntryKey_count.self]
                    }
                    set {
                        self[__PreferenceEntryKey_count.self] = newValue
                    }
                }

                fileprivate enum __PreferenceEntryKey_count: PreferenceKey {
                    fileprivate static let defaultValue: Int? = nil
                }
            }
            """
        }
    }

    @Test
    func `missing type annotation`() {

        assertMacro {
            """
            extension PreferenceValues {
                @PreferenceEntry var key = "default"
            }
            """
        } diagnostics: {
            """
            extension PreferenceValues {
                @PreferenceEntry var key = "default"
                ┬───────────────────────────────────
                ╰─ 🛑 @PreferenceEntry requires an explicit type annotation.
            }
            """
        }
    }

    @Test
    func `wrong context`() {

        assertMacro {
            """
            struct Foo {
                @PreferenceEntry var key: String = "default"
            }
            """
        } diagnostics: {
            """
            struct Foo {
                @PreferenceEntry var key: String = "default"
                ┬───────────────
                ╰─ 🛑 @PreferenceEntry can only be used inside an extension of PreferenceValues.
            }
            """
        }
    }

    @Test
    func `missing initializer`() {

        assertMacro {
            """
            extension PreferenceValues {
                @PreferenceEntry var key: String
            }
            """
        } diagnostics: {
            """
            extension PreferenceValues {
                @PreferenceEntry var key: String
                ┬───────────────────────────────
                ╰─ 🛑 @PreferenceEntry requires a default value initializer.
            }
            """
        }
    }
}
