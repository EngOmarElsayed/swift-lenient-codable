//
//  DefaultOnFailureTests.swift
//  LenientCodable
//
//  Created by Omar Elsayed on 24/08/2026.
//

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

// MARK: - Expansion

final class DefaultOnFailureExpansionTests: XCTestCase {
    override func invokeTest() {
        #if canImport(LenientCodableMacros)
        super.invokeTest()
        #endif
    }

    func testDefaultOnFailureOnPlainTypeUsesNilOnFailureWithDefault() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var count: Int = 0
            }
            """,
            expandedSource: """
            struct Order {
                var count: Int = 0

                private enum CodingKeys: String, CodingKey {
                    case count
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.count = LenientDecoding.nilOnFailure(Int.self, in: container, forKey: .count, decoder: decoder) ?? 0
                }
            }

            extension Order: Decodable {
            }
            """,
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnOptionalStillExpandsButWarnsRedundantOptional() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var status: String? = "unknown"
            }
            """,
            expandedSource: """
            struct Order {
                var status: String? = "unknown"

                private enum CodingKeys: String, CodingKey {
                    case status
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.status = LenientDecoding.nilOnFailure(String?.self, in: container, forKey: .status, decoder: decoder) ?? "unknown"
                }
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' already falls back to the default value when decoding fails — the optional is redundant",
                    line: 3,
                    column: 5,
                    severity: .warning,
                    fixIts: [FixItSpec(message: "change 'String?' to 'String'")]
                )
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnArrayUsesWholeArrayType() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var tags: [String] = []
            }
            """,
            expandedSource: """
            struct Order {
                var tags: [String] = []

                private enum CodingKeys: String, CodingKey {
                    case tags
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.tags = LenientDecoding.nilOnFailure([String].self, in: container, forKey: .tags, decoder: decoder) ?? []
                }
            }

            extension Order: Decodable {
            }
            """,
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnDictionaryUsesWholeDictionaryType() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var scores: [String: Int] = [:]
            }
            """,
            expandedSource: """
            struct Order {
                var scores: [String: Int] = [:]

                private enum CodingKeys: String, CodingKey {
                    case scores
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.scores = LenientDecoding.nilOnFailure([String: Int].self, in: container, forKey: .scores, decoder: decoder) ?? [:]
                }
            }

            extension Order: Decodable {
            }
            """,
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnOptionalArrayStillExpandsButWarnsRedundantOptional() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var tags: [String]? = []
            }
            """,
            expandedSource: """
            struct Order {
                var tags: [String]? = []

                private enum CodingKeys: String, CodingKey {
                    case tags
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.tags = LenientDecoding.nilOnFailure([String]?.self, in: container, forKey: .tags, decoder: decoder) ?? []
                }
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' already falls back to the default value when decoding fails — the optional is redundant",
                    line: 3,
                    column: 5,
                    severity: .warning,
                    fixIts: [FixItSpec(message: "change '[String]?' to '[String]'")]
                )
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnOptionalDictionaryStillExpandsButWarnsRedundantOptional() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var scores: [String: Int]? = [:]
            }
            """,
            expandedSource: """
            struct Order {
                var scores: [String: Int]? = [:]

                private enum CodingKeys: String, CodingKey {
                    case scores
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.scores = LenientDecoding.nilOnFailure([String: Int]?.self, in: container, forKey: .scores, decoder: decoder) ?? [:]
                }
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' already falls back to the default value when decoding fails — the optional is redundant",
                    line: 3,
                    column: 5,
                    severity: .warning,
                    fixIts: [FixItSpec(message: "change '[String: Int]?' to '[String: Int]'")]
                )
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureMixedWithOtherStrategies() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @Strict var id: Int
                @DefaultOnFailure var count: Int = 0
                var status: String?
            }
            """,
            expandedSource: """
            struct Order {
                var id: Int
                var count: Int = 0
                var status: String?

                private enum CodingKeys: String, CodingKey {
                    case id
                    case count
                    case status
                }

                init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.id = try container.decode(Int.self, forKey: .id)
                        self.count = LenientDecoding.nilOnFailure(Int.self, in: container, forKey: .count, decoder: decoder) ?? 0
                        // implicit @NilOnFailure (applied by @LenientDecodable)
                        self.status = LenientDecoding.nilOnFailure(String.self, in: container, forKey: .status, decoder: decoder)
                }
            }

            extension Order: Decodable {
            }
            """,
            macros: testMacros
        )
    }
}

// MARK: - Diagnostics

final class DefaultOnFailureDiagnosticTests: XCTestCase {
    override func invokeTest() {
        #if canImport(LenientCodableMacros)
        super.invokeTest()
        #endif
    }

    func testMissingDefaultValueIsRejected() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var count: Int
            }
            """,
            expandedSource: """
            struct Order {
                var count: Int
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires a default value — declare one with '= value'",
                    line: 3,
                    column: 5
                )
            ],
            macros: testMacros
        )
    }

    func testMissingDefaultValueDoesNotStopDiagnosingOtherProperties() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var count: Int
                @DefaultOnFailure var tags: [String?] = []
            }
            """,
            expandedSource: """
            struct Order {
                var count: Int
                var tags: [String?] = []
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires a default value — declare one with '= value'",
                    line: 3,
                    column: 5
                ),
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires non-optional elements — use '@NilOnFailure' to keep null placeholders",
                    line: 4,
                    column: 5,
                    fixIts: [
                        FixItSpec(message: "change '[String?]' to '[String]'"),
                        FixItSpec(message: "replace with '@NilOnFailure'"),
                    ]
                ),
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnArrayOfOptionalsIsRejected() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var tags: [String?] = []
            }
            """,
            expandedSource: """
            struct Order {
                var tags: [String?] = []
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires non-optional elements — use '@NilOnFailure' to keep null placeholders",
                    line: 3,
                    column: 5,
                    fixIts: [
                        FixItSpec(message: "change '[String?]' to '[String]'"),
                        FixItSpec(message: "replace with '@NilOnFailure'"),
                    ]
                )
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnOptionalArrayOfOptionalsIsRejected() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var tags: [String?]? = []
            }
            """,
            expandedSource: """
            struct Order {
                var tags: [String?]? = []
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires non-optional elements — use '@NilOnFailure' to keep null placeholders",
                    line: 3,
                    column: 5,
                    fixIts: [
                        FixItSpec(message: "change '[String?]?' to '[String]'"),
                        FixItSpec(message: "replace with '@NilOnFailure'"),
                    ]
                )
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnDictionaryOfOptionalValuesIsRejected() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var scores: [String: Int?] = [:]
            }
            """,
            expandedSource: """
            struct Order {
                var scores: [String: Int?] = [:]
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires non-optional values — use '@NilOnFailure' to keep null placeholders",
                    line: 3,
                    column: 5,
                    fixIts: [
                        FixItSpec(message: "change '[String: Int?]' to '[String: Int]'"),
                        FixItSpec(message: "replace with '@NilOnFailure'"),
                    ]
                )
            ],
            macros: testMacros
        )
    }

    func testDefaultOnFailureOnOptionalDictionaryOfOptionalValuesIsRejected() {
        assertMacroExpansion(
            """
            @LenientDecodable
            struct Order {
                @DefaultOnFailure var scores: [String: Int?]? = [:]
            }
            """,
            expandedSource: """
            struct Order {
                var scores: [String: Int?]? = [:]
            }

            extension Order: Decodable {
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'@DefaultOnFailure' requires non-optional values — use '@NilOnFailure' to keep null placeholders",
                    line: 3,
                    column: 5,
                    fixIts: [
                        FixItSpec(message: "change '[String: Int?]?' to '[String: Int]'"),
                        FixItSpec(message: "replace with '@NilOnFailure'"),
                    ]
                )
            ],
            macros: testMacros
        )
    }
}

// MARK: - Integration (macro + runtime + JSONDecoder)

#if canImport(LenientCodableMacros)
import Foundation
import Testing
import LenientCodable

/// End-to-end fixture: `@DefaultOnFailure` expands through the real macro
/// implementation, calls the real `LenientDecoding` runtime, and is decoded
/// by a real `JSONDecoder` — exactly what a package consumer gets.
@LenientDecodable
fileprivate struct Settings {
    @DefaultOnFailure var retries: Int = 3
    @DefaultOnFailure var mode: String? = "auto"
    @DefaultOnFailure var tags: [String] = ["default"]
    @DefaultOnFailure var limits: [String: Int] = ["max": 10]
}

@Suite("@DefaultOnFailure integration (macro + runtime + JSONDecoder)")
struct DefaultOnFailureIntegrationTests {
    @Test("happy path: all present and valid → decoded values, defaults unused")
    func happyPath() throws {
        let json = #"""
        {
            "retries": 7,
            "mode": "manual",
            "tags": ["a", "b"],
            "limits": { "max": 99 }
        }
        """#
        let settings = try decode(Settings.self, json)
        #expect(settings.retries == 7)
        #expect(settings.mode == "manual")
        #expect(settings.tags == ["a", "b"])
        #expect(settings.limits == ["max": 99])
    }

    @Test("missing keys → defaults, decode survives")
    func missingKeys() throws {
        let settings = try decode(Settings.self, "{}")
        #expect(settings.retries == 3)
        #expect(settings.mode == "auto")
        #expect(settings.tags == ["default"])
        #expect(settings.limits == ["max": 10])
    }

    @Test("type mismatch → default, decode survives")
    func typeMismatch() throws {
        let json = #"""
        {
            "retries": "many",
            "mode": 5,
            "tags": ["a"],
            "limits": { "max": 1 }
        }
        """#
        let settings = try decode(Settings.self, json)
        #expect(settings.retries == 3)
        #expect(settings.mode == "auto")
        #expect(settings.tags == ["a"])
        #expect(settings.limits == ["max": 1])
    }

    @Test("JSON null → default")
    func nullValue() throws {
        let json = #"""
        {
            "retries": null,
            "mode": null,
            "tags": null,
            "limits": null
        }
        """#
        let settings = try decode(Settings.self, json)
        #expect(settings.retries == 3)
        #expect(settings.mode == "auto")
        #expect(settings.tags == ["default"])
        #expect(settings.limits == ["max": 10])
    }

    @Test("one broken array element → WHOLE array falls back to default")
    func brokenArrayElementReplacesWholeArray() throws {
        let json = #"""
        {
            "tags": ["a", 5]
        }
        """#
        let settings = try decode(Settings.self, json)
        #expect(settings.tags == ["default"])
    }

    @Test("one broken dictionary value → WHOLE dictionary falls back to default")
    func brokenDictionaryValueReplacesWholeDictionary() throws {
        let json = #"""
        {
            "limits": { "max": 5, "min": "low" }
        }
        """#
        let settings = try decode(Settings.self, json)
        #expect(settings.limits == ["max": 10])
    }
}

// MARK: - Helper

private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
    try JSONDecoder().decode(T.self, from: Data(json.utf8))
}
#endif
