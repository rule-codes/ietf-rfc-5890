import IETF_RFC_5890

extension IdnaTestV2 {
    struct Case {
        let number: Int
        let source: String
        let unicode: String
        let unicodeFails: Bool
        let ascii: String
        let asciiFails: Bool
        let statuses: Set<String>
    }
}

extension IdnaTestV2.Case {
    private var labels: [Substring] {
        (ascii.hasSuffix(".") ? ascii.dropLast() : ascii[...]).split(separator: ".", omittingEmptySubsequences: false)
    }

    var hasEmptyLabel: Bool {
        labels.contains(where: \.isEmpty)
    }

    var fits: Bool {
        labels.allSatisfy { $0.utf8.count <= 63 } && labels.joined(separator: ".").utf8.count <= 253
    }

    var isTaken: Bool {
        do throws(IETF.RFC.`5890`.IDNA.Error) {
            _ = try IETF.RFC.`5890`.IDNA.toASCII(source)
            return true
        } catch {
            return false
        }
    }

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
