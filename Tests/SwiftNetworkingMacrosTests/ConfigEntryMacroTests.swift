import MacroTesting
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing
@testable import SwiftNetworkingMacros

@Suite(
    .macros(
        ["ConfigEntry": ConfigEntryMacro.self],
        record: .missing
    )
)
struct `ConfigEntry Tests` {}

extension `ConfigEntry Tests` {

    @Test
    func `basic string expansion`() {

        assertMacro {
            """
            extension ConfigurationValues {
                @ConfigEntry var key: String = "default"
            }
            """
        } expansion: {
            """
            extension ConfigurationValues {
                var key: String {
                    get {
                        self[__ConfigEntryKey_key.self]
                    }
                    set {
                        self[__ConfigEntryKey_key.self] = newValue
                    }
                }

                fileprivate enum __ConfigEntryKey_key: ConfigurationKey {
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
            extension ConfigurationValues {
                @ConfigEntry var count: Int? = nil
            }
            """
        } expansion: {
            """
            extension ConfigurationValues {
                var count: Int? {
                    get {
                        self[__ConfigEntryKey_count.self]
                    }
                    set {
                        self[__ConfigEntryKey_count.self] = newValue
                    }
                }

                fileprivate enum __ConfigEntryKey_count: ConfigurationKey {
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
            extension ConfigurationValues {
                @ConfigEntry var key = "default"
            }
            """
        } diagnostics: {
            """
            extension ConfigurationValues {
                @ConfigEntry var key = "default"
                ┬───────────────────────────────
                ╰─ 🛑 @ConfigEntry requires an explicit type annotation.
            }
            """
        }
    }

    @Test
    func `wrong context`() {

        assertMacro {
            """
            struct Foo {
                @ConfigEntry var key: String = "default"
            }
            """
        } diagnostics: {
            """
            struct Foo {
                @ConfigEntry var key: String = "default"
                ┬───────────
                ╰─ 🛑 @ConfigEntry can only be used inside an extension of ConfigurationValues.
            }
            """
        }
    }

    @Test
    func `missing initializer`() {

        assertMacro {
            """
            extension ConfigurationValues {
                @ConfigEntry var key: String
            }
            """
        } diagnostics: {
            """
            extension ConfigurationValues {
                @ConfigEntry var key: String
                ┬───────────────────────────
                ╰─ 🛑 @ConfigEntry requires a default value initializer.
            }
            """
        }
    }
}
