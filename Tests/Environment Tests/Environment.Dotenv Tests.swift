import Environment
import Testing

enum `Environment.Dotenv Tests` {}

extension `Environment.Dotenv Tests` {
    @Suite
    struct Test {
        @Test
        func `Parses basic key-value pairs`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=bar\nBAZ=qux\n")
            #expect(dotenv.values["FOO"] == "bar")
            #expect(dotenv.values["BAZ"] == "qux")
            #expect(dotenv.values.count == 2)
        }

        @Test
        func `Skips full-line comments`() throws {
            let dotenv = try Environment.Dotenv(
                parsing: "# a comment\nFOO=bar\n  # indented comment\nBAZ=qux\n"
            )
            #expect(dotenv.values.count == 2)
            #expect(dotenv.values["FOO"] == "bar")
            #expect(dotenv.values["BAZ"] == "qux")
        }

        @Test
        func `Allows a comment after a closing quote`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=\"bar\" # trailing comment\n")
            #expect(dotenv.values["FOO"] == "bar")
        }

        @Test
        func `Skips optional export prefix`() throws {
            let dotenv = try Environment.Dotenv(parsing: "export FOO=bar\n")
            #expect(dotenv.values["FOO"] == "bar")
        }

        @Test
        func `Key literally starting with export is not treated as the prefix`() throws {
            let dotenv = try Environment.Dotenv(parsing: "exportFOO=bar\n")
            #expect(dotenv.values["exportFOO"] == "bar")
        }

        @Test
        func `Parses double-quoted value`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=\"bar baz\"\n")
            #expect(dotenv.values["FOO"] == "bar baz")
        }

        @Test
        func `Parses single-quoted value literally, without interpreting escapes`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO='bar \\n baz'\n")
            #expect(dotenv.values["FOO"] == "bar \\n baz")
        }

        @Test
        func `Double-quoted value supports backslash escapes`() throws {
            let input = "FOO=\"line1\\nline2\\ttab\\\\slash\\\"quote\"\n"
            let dotenv = try Environment.Dotenv(parsing: input)
            #expect(dotenv.values["FOO"] == "line1\nline2\ttab\\slash\"quote")
        }

        @Test
        func `Double-quoted value may span multiple physical lines`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=\"line one\nline two\"\n")
            #expect(dotenv.values["FOO"] == "line one\nline two")
        }

        @Test
        func `Single-quoted value may span multiple physical lines`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO='line one\nline two'\n")
            #expect(dotenv.values["FOO"] == "line one\nline two")
        }

        @Test
        func `Normalizes CRLF line endings`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=bar\r\nBAZ=qux\r\n")
            #expect(dotenv.values["FOO"] == "bar")
            #expect(dotenv.values["BAZ"] == "qux")
        }

        @Test
        func `Skips blank lines`() throws {
            let dotenv = try Environment.Dotenv(parsing: "\n\nFOO=bar\n\n\nBAZ=qux\n\n")
            #expect(dotenv.values.count == 2)
            #expect(dotenv.values["FOO"] == "bar")
            #expect(dotenv.values["BAZ"] == "qux")
        }

        @Test
        func `Trims surrounding whitespace on key and unquoted value`() throws {
            let dotenv = try Environment.Dotenv(parsing: "  FOO  =  bar  \n")
            #expect(dotenv.values["FOO"] == "bar")
        }

        @Test
        func `Allows an empty unquoted value`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=\n")
            #expect(dotenv.values["FOO"]?.isEmpty == true)
        }

        @Test
        func `Later duplicate key overwrites earlier value`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=first\nFOO=second\n")
            #expect(dotenv.values["FOO"] == "second")
            #expect(dotenv.values.count == 1)
        }

        @Test
        func `Invalid key throws invalidKey with the offending line`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "1FOO=bar\n")
                Issue.record("Expected Environment.Dotenv.Error.invalidKey")
            } catch {
                #expect(error == .invalidKey(line: 1))
            }
        }

        @Test
        func `Key admits interior hyphens`() throws {

            let dotenv = try Environment.Dotenv(
                parsing: """
                    LOCAL-SSL-SERVER-CRT=cert_content
                    LOCAL-SSL-SERVER-KEY=key_content
                    APPLE-DEVELOPER-MERCHANTID-DOMAIN-ASSOCIATION=association_content
                    """
            )
            #expect(dotenv.values["LOCAL-SSL-SERVER-CRT"] == "cert_content")
            #expect(dotenv.values["LOCAL-SSL-SERVER-KEY"] == "key_content")
            #expect(
                dotenv.values["APPLE-DEVELOPER-MERCHANTID-DOMAIN-ASSOCIATION"]
                    == "association_content"
            )
            #expect(dotenv.values.count == 3)
        }

        @Test
        func `A leading hyphen still throws invalidKey`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "-FOO=bar\n")
                Issue.record("Expected Environment.Dotenv.Error.invalidKey")
            } catch {
                #expect(error == .invalidKey(line: 1))
            }
        }

        @Test
        func `A truly malformed line still aborts the parse despite hyphen support`() {

            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "FOO!BAR=baz\n")
                Issue.record("Expected Environment.Dotenv.Error.missingSeparator")
            } catch {
                #expect(error == .missingSeparator(line: 1))
            }
        }

        @Test
        func `Missing separator throws missingSeparator with the offending line`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "FOO bar\n")
                Issue.record("Expected Environment.Dotenv.Error.missingSeparator")
            } catch {
                #expect(error == .missingSeparator(line: 1))
            }
        }

        @Test
        func `Trailing content after a closing quote throws missingSeparator`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "FOO=\"bar\" garbage\n")
                Issue.record("Expected Environment.Dotenv.Error.missingSeparator")
            } catch {
                #expect(error == .missingSeparator(line: 1))
            }
        }

        @Test
        func `Unterminated double quote throws unterminatedQuote with the opening line`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "FOO=\"bar\n")
                Issue.record("Expected Environment.Dotenv.Error.unterminatedQuote")
            } catch {
                #expect(error == .unterminatedQuote(line: 1))
            }
        }

        @Test
        func `Unterminated single quote throws unterminatedQuote with the opening line`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "FOO='bar\n")
                Issue.record("Expected Environment.Dotenv.Error.unterminatedQuote")
            } catch {
                #expect(error == .unterminatedQuote(line: 1))
            }
        }

        @Test
        func `Invalid escape sequence throws invalidEscape with the offending line`() {
            do throws(Environment.Dotenv.Error) {
                _ = try Environment.Dotenv(parsing: "FOO=\"bar\\zbaz\"\n")
                Issue.record("Expected Environment.Dotenv.Error.invalidEscape")
            } catch {
                #expect(error == .invalidEscape(line: 1))
            }
        }

        @Test
        func `Snapshot can be created from a parsed Dotenv`() throws {
            let dotenv = try Environment.Dotenv(parsing: "FOO=bar\nBAZ=qux\n")
            let snapshot = Environment.Snapshot(dotenv)
            #expect(snapshot.values == dotenv.values)
            #expect(snapshot["FOO"] == "bar")
        }

        @Test(
            arguments: [
                ("", [:]),
                ("# only a comment", [:]),
                (" \t", [:]),
                ("FOO=bar", ["FOO": "bar"]),
                ("FOO=", ["FOO": ""]),
                ("FOO=a # b\n", ["FOO": "a # b"]),
                ("FOO=a\"b'c\n", ["FOO": "a\"b'c"]),
                ("FOO=a\rb\r\r\nBAR=c\n", ["FOO": "a\rb\r", "BAR": "c"]),
                ("FOO='a' # b\nBAR=\"c\"\t# d\nBAZ=e\n", ["FOO": "a", "BAR": "c", "BAZ": "e"]),
                ("FOO=\"\"\nBAR=''\n", ["FOO": "", "BAR": ""]),
                ("FOO=\"a\\rb\"\n", ["FOO": "a\rb"]),
                ("_A.b-1=c\n", ["_A.b-1": "c"]),
                ("export\t FOO=bar\n", ["FOO": "bar"]),
                ("export=bar\n", ["export": "bar"]),
                ("FOO=caf\u{E9}\n", ["FOO": "caf\u{E9}"]),
            ] as [(String, [String: String])]
        )
        func `Each form of a line gives exactly its variables`(text: String, values: [String: String]) throws {
            #expect(try Environment.Dotenv(parsing: text).values == values)
        }

        @Test(
            arguments: [
                ("\n# comment\n\n1FOO=bar", .invalidKey(line: 4)),
                ("FOO=bar\r\n=baz", .invalidKey(line: 2)),
                ("export 1FOO=bar", .invalidKey(line: 1)),
                ("FOO='a\nb'\nBAR", .missingSeparator(line: 3)),
                ("export FOO", .missingSeparator(line: 1)),
                ("export", .missingSeparator(line: 1)),
                ("FOO='a\nb' c", .missingSeparator(line: 2)),
                ("FOO=\"a\nb\" c", .missingSeparator(line: 2)),
                ("\nFOO=\"a\nb", .unterminatedQuote(line: 2)),
                ("\nFOO='a\nb", .unterminatedQuote(line: 2)),
                ("FOO=\"", .unterminatedQuote(line: 1)),
                ("FOO='", .unterminatedQuote(line: 1)),
                ("\nFOO=\"a\\", .unterminatedQuote(line: 2)),
                ("FOO=\"a\nb\\z\"", .invalidEscape(line: 2)),
            ] as [(String, Environment.Dotenv.Error)]
        )
        func `Each malformed text names its first line that is wrong`(text: String, error: Environment.Dotenv.Error) {
            #expect(throws: error) { try Environment.Dotenv(parsing: text) }
        }
    }
}
