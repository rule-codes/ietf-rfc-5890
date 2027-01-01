import IETF_RFC
import IETF_RFC_3492
import Testing

@testable import IETF_RFC_5890

enum `IDNA Tests` {}

extension `IDNA Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `IDNA Tests`.Test.Unit {

    @Test
    func `ToASCII: German domain`() throws {
        let input = "münchen.de"
        let expected = "xn--mnchen-3ya.de"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Japanese domain`() throws {
        let input = "日本.jp"
        let expected = "xn--wgv71a.jp"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Chinese domain`() throws {
        let input = "中国.cn"
        let expected = "xn--fiqs8s.cn"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Arabic domain`() throws {
        let input = "مصر.eg"
        let expected = "xn--wgbh1c.eg"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Russian domain`() throws {
        let input = "россия.ru"
        let expected = "xn--h1alffa9f.ru"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Korean domain`() throws {
        let input = "한국.kr"
        let expected = "xn--3e0b707e.kr"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Mixed ASCII and non-ASCII`() throws {
        let input = "www.münchen.example.com"
        let expected = "www.xn--mnchen-3ya.example.com"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Already ASCII`() throws {
        let input = "example.com"
        let expected = "example.com"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToUnicode: German A-label`() throws {
        let input = "xn--mnchen-3ya.de"
        let expected = "münchen.de"

        let result = try IETF.RFC.`5890`.IDNA.toUnicode(input)
        #expect(result == expected)
    }

    @Test
    func `ToUnicode: Japanese A-label`() throws {
        let input = "xn--wgv71a.jp"
        let expected = "日本.jp"

        let result = try IETF.RFC.`5890`.IDNA.toUnicode(input)
        #expect(result == expected)
    }

    @Test
    func `ToUnicode: Chinese A-label`() throws {
        let input = "xn--fiqs8s.cn"
        let expected = "中国.cn"

        let result = try IETF.RFC.`5890`.IDNA.toUnicode(input)
        #expect(result == expected)
    }

    @Test
    func `ToUnicode: Mixed A-labels and ASCII`() throws {
        let input = "www.xn--mnchen-3ya.example.com"
        let expected = "www.münchen.example.com"

        let result = try IETF.RFC.`5890`.IDNA.toUnicode(input)
        #expect(result == expected)
    }

    @Test
    func `ToUnicode: Already Unicode`() throws {
        let input = "example.com"
        let expected = "example.com"

        let result = try IETF.RFC.`5890`.IDNA.toUnicode(input)
        #expect(result == expected)
    }

    @Test
    func `isALabel: Valid A-label`() {
        #expect(IETF.RFC.`5890`.IDNA.isALabel("xn--mnchen-3ya"))
        #expect(IETF.RFC.`5890`.IDNA.isALabel("xn--wgv71a"))
        #expect(IETF.RFC.`5890`.IDNA.isALabel("XN--MNCHEN-3YA"))
    }

    @Test
    func `isALabel: Not an A-label`() {
        #expect(!IETF.RFC.`5890`.IDNA.isALabel("example"))
        #expect(!IETF.RFC.`5890`.IDNA.isALabel("münchen"))
        #expect(!IETF.RFC.`5890`.IDNA.isALabel("xn-test"))
    }

    @Test
    func `isULabel: Valid U-label`() {
        #expect(IETF.RFC.`5890`.IDNA.isULabel("münchen"))
        #expect(IETF.RFC.`5890`.IDNA.isULabel("日本"))
        #expect(IETF.RFC.`5890`.IDNA.isULabel("café"))
    }

    @Test
    func `isULabel: Not a U-label`() {
        #expect(!IETF.RFC.`5890`.IDNA.isULabel("example"))
        #expect(!IETF.RFC.`5890`.IDNA.isULabel("xn--mnchen-3ya"))
    }

    @Test
    func `isNRLDHLabel: Valid NR-LDH label`() {
        #expect(IETF.RFC.`5890`.IDNA.isNRLDHLabel("example"))
        #expect(IETF.RFC.`5890`.IDNA.isNRLDHLabel("test-123"))
        #expect(IETF.RFC.`5890`.IDNA.isNRLDHLabel("com"))
    }

    @Test
    func `isNRLDHLabel: Not an NR-LDH label`() {
        #expect(!IETF.RFC.`5890`.IDNA.isNRLDHLabel("münchen"))
        #expect(!IETF.RFC.`5890`.IDNA.isNRLDHLabel("xn--mnchen-3ya"))
    }
}

extension `IDNA Tests`.Test.`Edge Case` {

    @Test
    func `RFC 5890 §2.3.2.1: ToUnicode checks the 63-octet A-label bound before decoding`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.labelTooLong) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--" + String(repeating: "!", count: 60))
        }
    }

    @Test
    func `RFC 5891 §5.3: ToUnicode rejects a fake A-label that encodes pure ASCII`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--abc-.example")
        }
    }

    @Test
    func `RFC 5891 §5.3: ToUnicode rejects an A-label whose U-label is not in NFC`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--cafe-yvc.com")
        }
    }

    @Test
    func `RFC 5891 §5.3: ToUnicode rejects an ACE prefix without a Punycode payload`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidACEPrefix) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--.example")
        }
    }

    @Test
    func `RFC 5890 §2.3.2.1: ToUnicode rejects an A-label longer than 63 octets`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.labelTooLong) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--wgvaaaaaaaaaaaaaaaaaaaaaaaa295fbabbbbbbbbbbbbbbbbbbbbbbb04837bcaccccccccccccccccccccccc")
        }
    }

    @Test
    func `RFC 5891 §5.3: ToUnicode accepts a canonical A-label in mixed case`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toUnicode("Xn--Mnchen-3ya") == "münchen")
    }

    @Test
    func `RFC 5890 §2.3.2.1: ToASCII yields the same A-label for canonically equivalent U-labels`() throws {
        let precomposed = try IETF.RFC.`5890`.IDNA.toASCII("\u{03B5}\u{03BB}\u{03BB}\u{03AC}\u{03B4}\u{03B1}")
        let decomposed = try IETF.RFC.`5890`.IDNA.toASCII("\u{03B5}\u{03BB}\u{03BB}\u{03B1}\u{0301}\u{03B4}\u{03B1}")
        #expect(precomposed == "xn--hxakic4aa")
        #expect(decomposed == precomposed)
    }

    @Test
    func `RFC 5890 §2.3.2.1: ToUnicode output of an NFC A-label is in NFC`() throws {
        let unicode = try IETF.RFC.`5890`.IDNA.toUnicode(IETF.RFC.`5890`.IDNA.toASCII("cafe\u{0301}"))
        #expect(Array(unicode.utf8) == Array("caf\u{00E9}".utf8))
    }

    @Test
    func `RFC 1034 §3.1: ToASCII preserves the root label of an absolute domain name`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("münchen.de.") == "xn--mnchen-3ya.de.")
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("Example.COM.") == "example.com.")
    }

    @Test
    func `RFC 1034 §3.1: ToUnicode preserves the root label of an absolute domain name`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toUnicode("xn--mnchen-3ya.de.") == "münchen.de.")
        #expect(try IETF.RFC.`5890`.IDNA.toUnicode("example.com.") == "example.com.")
    }

    @Test
    func `RFC 1034 §3.1: Only the final label may be the empty root label`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.emptyLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("example..com")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.emptyLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII(".")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.emptyLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("example.com..")
        }
    }

    @Test
    func `RFC 5891 §5.4: ToASCII validates an A-label it is given`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("XN--MNCHEN-3YA.de") == "xn--mnchen-3ya.de")
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("xn--abc-.example")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("xn--cafe-yvc.com")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidACEPrefix) {
            try IETF.RFC.`5890`.IDNA.toASCII("xn--.example")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.punycodeError(.badInput)) {
            try IETF.RFC.`5890`.IDNA.toASCII("xn--invalid!!!")
        }
    }

    @Test
    func `RFC 5890 §2.3.1: ToASCII rejects an ASCII label outside the LDH rules`() {
        for name in ["ex_ample.com", "-example.com", "example-.com", "exa mple.com", "example.c*m"] {
            #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel, "\(name)") {
                try IETF.RFC.`5890`.IDNA.toASCII(name)
            }
        }
    }

    @Test
    func `RFC 5890 §2.3.1: ToUnicode rejects an ASCII label outside the LDH rules`() {
        for name in ["ex_ample.com", "-example.com", "example-.com"] {
            #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel, "\(name)") {
                try IETF.RFC.`5890`.IDNA.toUnicode(name)
            }
        }
    }

    @Test
    func `RFC 5891 §4.2.3.1: A U-label may not start or end with a hyphen or hold hyphens in positions 3 and 4`() {
        for name in ["-münchen.de", "münchen-.de", "mü--nchen.de", "mün_chen.de"] {
            #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel, "\(name)") {
                try IETF.RFC.`5890`.IDNA.toASCII(name)
            }
            #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel, "\(name)") {
                try IETF.RFC.`5890`.IDNA.toUnicode(name)
            }
        }
    }

    @Test
    func `RFC 5891 §4.2.3.2: A U-label may not start with a combining mark`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("\u{0301}abcé.com")
        }
    }

    @Test
    func `RFC 1034 §3.1: A name is at most 253 octets in its ASCII form`() throws {
        let label = String(repeating: "a", count: 63)
        let longest = [label, label, label, String(repeating: "b", count: 61)].joined(separator: ".")
        #expect(try IETF.RFC.`5890`.IDNA.toASCII(longest) == longest)
        #expect(try IETF.RFC.`5890`.IDNA.toASCII(longest + ".") == longest + ".")
        #expect(try IETF.RFC.`5890`.IDNA.toUnicode(longest) == longest)
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.nameTooLong) {
            try IETF.RFC.`5890`.IDNA.toASCII(longest + "b")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.nameTooLong) {
            try IETF.RFC.`5890`.IDNA.toUnicode(longest + "b")
        }
    }

    @Test
    func `RFC 1034 §3.1: ToUnicode measures a U-label by its A-label`() {
        let label = String(repeating: "a", count: 63)
        let name = [label, label, label, "münchen", String(repeating: "b", count: 50)].joined(separator: ".")
        #expect(name.utf8.count <= IETF.RFC.`5890`.IDNA.maxNameLength)
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.nameTooLong) {
            try IETF.RFC.`5890`.IDNA.toUnicode(name)
        }
    }

    @Test
    func `ToASCII: Greek domain`() throws {
        let input = "ελλάδα.gr"
        let expected = "xn--hxakic4aa.gr"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Uppercase to lowercase`() throws {
        let input = "Example.COM"
        let expected = "example.com"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `RFC 5890 §2.3.2.1: ToASCII normalizes a decomposed U-label to NFC`() throws {
        let input = "caf\u{0065}\u{0301}.com"
        let expected = "xn--caf-dma.com"

        let result = try IETF.RFC.`5890`.IDNA.toASCII(input)
        #expect(result == expected)
    }

    @Test
    func `ToUnicode: Uppercase A-label prefix`() throws {
        let input = "XN--MNCHEN-3YA.DE"
        let expected = "münchen.de"

        let result = try IETF.RFC.`5890`.IDNA.toUnicode(input)
        #expect(result == expected)
    }

    @Test
    func `ToASCII: Empty label`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.emptyLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("")
        }
    }

    @Test
    func `ToASCII: Label too long`() {

        let longLabel = String(repeating: "日本語", count: 25)

        #expect(throws: IETF.RFC.`5890`.IDNA.Error.labelTooLong) {
            try IETF.RFC.`5890`.IDNA.toASCII(longLabel)
        }
    }

    @Test
    func `RFC 3492 §6.2: ToUnicode reports the Punycode decoding failure`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.punycodeError(.badInput)) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--invalid!!!")
        }
    }

    @Test
    func `ToUnicode: Empty label`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.emptyLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("")
        }
    }
}

extension `IDNA Tests`.Test.Integration {

    @Test
    func `Round-trip: German`() throws {
        let original = "münchen.de"

        let ascii = try IETF.RFC.`5890`.IDNA.toASCII(original)
        let unicode = try IETF.RFC.`5890`.IDNA.toUnicode(ascii)

        #expect(unicode == original)
    }

    @Test
    func `Round-trip: Japanese`() throws {
        let original = "日本語.jp"

        let ascii = try IETF.RFC.`5890`.IDNA.toASCII(original)
        let unicode = try IETF.RFC.`5890`.IDNA.toUnicode(ascii)

        #expect(unicode == original)
    }

    @Test
    func `Round-trip: Multiple non-ASCII labels`() throws {
        let original = "münchen.café.example.日本"

        let ascii = try IETF.RFC.`5890`.IDNA.toASCII(original)
        let unicode = try IETF.RFC.`5890`.IDNA.toUnicode(ascii)

        #expect(unicode == original)
    }

    @Test
    func `Round-trip: ASCII domain`() throws {
        let original = "example.com"

        let ascii = try IETF.RFC.`5890`.IDNA.toASCII(original)
        let unicode = try IETF.RFC.`5890`.IDNA.toUnicode(ascii)

        #expect(unicode == original)
    }

    @Test
    func `Real-world: Internationalized TLDs`() throws {

        let india = "example.भारत"
        let indiaASCII = try IETF.RFC.`5890`.IDNA.toASCII(india)
        #expect(indiaASCII.hasSuffix(".xn--h2brj9c"))

        let china = "example.中国"
        let chinaASCII = try IETF.RFC.`5890`.IDNA.toASCII(china)
        #expect(chinaASCII.hasSuffix(".xn--fiqs8s"))

        let russia = "example.рф"
        let russiaASCII = try IETF.RFC.`5890`.IDNA.toASCII(russia)
        #expect(russiaASCII.hasSuffix(".xn--p1ai"))
    }

    @Test
    func `Real-world: Popular internationalized domains`() throws {
        let domains = [
            ("bücher.de", "xn--bcher-kva.de"),
            ("naïve.com", "xn--nave-6pa.com"),
            ("café.fr", "xn--caf-dma.fr"),
            ("zürich.ch", "xn--zrich-kva.ch"),
        ]

        for (unicode, ascii) in domains {
            let result = try IETF.RFC.`5890`.IDNA.toASCII(unicode)
            #expect(result == ascii, "Failed for \(unicode)")

            let roundtrip = try IETF.RFC.`5890`.IDNA.toUnicode(result)
            #expect(roundtrip == unicode, "Round-trip failed for \(unicode)")
        }
    }
}

extension `IDNA Tests`.Test.`Edge Case` {

    @Test
    func `RFC 5892 section 2: An upper case letter in a U-label is refused in both directions`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("M\u{00FC}nchen.de")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("M\u{00DC}NCHEN.de")
        }
    }

    @Test
    func `RFC 5892 section 3: A code point that IDNA2008 disallows is refused`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("\u{2603}.com")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--n3h.com")
        }
    }

    @Test
    func `RFC 5892 appendix A: A contextual code point is taken only where its rule allows it`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("l\u{00B7}l").hasPrefix("xn--"))
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("\u{0915}\u{094D}\u{200D}\u{0937}").hasPrefix("xn--"))
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("a\u{00B7}b")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("ab\u{200D}c")
        }
    }

    @Test
    func `RFC 5893 section 2: Every label of a name with a right to left label keeps the Bidi rule`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("\u{05D0}\u{05D1}.com").hasPrefix("xn--"))
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("1a.com") == "1a.com")
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("a\u{05D0}.com")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("1a.\u{05D0}")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("1a.xn--4db")
        }
    }

    @Test
    func `The label predicates look only at the xn-- prefix and at ASCII, and do not decode or validate`() {
        #expect(IETF.RFC.`5890`.IDNA.isALabel("Xn--!!!"))
        #expect(IETF.RFC.`5890`.IDNA.isALabel("xn--"))
        #expect(IETF.RFC.`5890`.IDNA.isULabel("-\u{00FC}-"))
        #expect(IETF.RFC.`5890`.IDNA.isNRLDHLabel("not a label!"))
    }

    @Test
    func `RFC 5890 §2.3.2.1: An A-label of 63 octets is valid in both directions, one of 64 is too long`() throws {
        let longest = String(repeating: "a", count: 55) + "\u{00FC}"
        let label = "xn--" + String(repeating: "a", count: 55) + "-8yf"
        #expect(label.utf8.count == IETF.RFC.`5890`.IDNA.maxLabelLength)
        #expect(try IETF.RFC.`5890`.IDNA.toASCII(longest) == label)
        #expect(try IETF.RFC.`5890`.IDNA.toUnicode(label) == longest)
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.labelTooLong) {
            try IETF.RFC.`5890`.IDNA.toASCII("a" + longest)
        }
    }

    @Test
    func `RFC 5891 §5.3: An A-label whose NFC form needs more than 63 octets is too long`() throws {
        let label = try "xn--" + Punycode.encode(String(repeating: "\u{0958}", count: 35))
        #expect(label.utf8.count <= IETF.RFC.`5890`.IDNA.maxLabelLength)
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.labelTooLong) {
            try IETF.RFC.`5890`.IDNA.toUnicode(label)
        }
    }

    @Test
    func `RFC 5891 §4.2.3.2: A label that begins with a combining mark is refused in both directions`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("\u{0301}a")
        }
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toUnicode("xn--a-wbb")
        }
    }

    @Test
    func `RFC 3492 §6.4: ToASCII reports a label whose Punycode overflows`() {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.punycodeError(.overflow)) {
            try IETF.RFC.`5890`.IDNA.toASCII(String(repeating: "a", count: 25_000) + "\u{3134A}")
        }
    }

    @Test
    func `RFC 5891 §4.2.3.1: Hyphens in both the third and the fourth place are refused, one alone is not`() throws {
        #expect(throws: IETF.RFC.`5890`.IDNA.Error.invalidLabel) {
            try IETF.RFC.`5890`.IDNA.toASCII("\u{00FC}b--c")
        }
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("\u{00FC}b-c").hasPrefix("xn--"))
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("\u{00FC}bc-d").hasPrefix("xn--"))
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("\u{00FC}bcd--e").hasPrefix("xn--"))
    }

    @Test
    func `RFC 5890 §2.3.2.4: Every ASCII letter is compared without case, and no other octet changes`() throws {
        #expect(try IETF.RFC.`5890`.IDNA.toASCII("ABCDEFGHIJKLMNOPQRSTUVWXYZ-0123456789") == "abcdefghijklmnopqrstuvwxyz-0123456789")
    }
}
