import IETF_RFC_5890

extension IdnaTestV2 {
    struct Case {
        let number: Int
        let source: String
        let unicode: String
        let unicodeFails: Bool
        let ascii: String
        let asciiFails: Bool
    }
}

extension IdnaTestV2.Case {
    var agrees: Bool {
        Self.agrees(expected: unicode, fails: unicodeFails) { () throws(IETF.RFC.`5890`.IDNA.Error) in
            try IETF.RFC.`5890`.IDNA.toUnicode(source)
        }
            && Self.agrees(expected: ascii, fails: asciiFails) { () throws(IETF.RFC.`5890`.IDNA.Error) in
                try IETF.RFC.`5890`.IDNA.toASCII(source)
            }
    }

    private static func agrees(
        expected: String,
        fails: Bool,
        _ operation: () throws(IETF.RFC.`5890`.IDNA.Error) -> String
    ) -> Bool {
        do throws(IETF.RFC.`5890`.IDNA.Error) {
            let result = try operation()
            return !fails && result.utf8.elementsEqual(expected.utf8)
        } catch {
            return fails
        }
    }
}
