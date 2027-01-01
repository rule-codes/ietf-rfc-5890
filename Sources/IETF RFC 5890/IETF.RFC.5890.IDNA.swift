public import IETF_RFC
import IETF_RFC_3492
internal import IETF_RFC_5892
internal import IETF_RFC_5893

extension IETF.RFC.`5890` {

    public enum IDNA {}
}

extension IETF.RFC.`5890`.IDNA {

    public static let acePrefix = "xn--"

    public static let maxLabelLength = 63

    public static let maxNameLength = 253
}

extension IETF.RFC.`5890`.IDNA {

    public static func toASCII(_ input: String) throws(Error) -> String {
        var name = ""
        var labels: [String] = []
        let isAbsolute = try forEachLabel(of: input) { (label: Substring) throws(Error) in
            let asciiLabel = try toLabelASCII(String(label))
            if !name.isEmpty {
                name.append(".")
            }
            name += asciiLabel
            labels.append(try toLabelUnicode(asciiLabel))
        }

        try checkDirections(of: labels)

        guard name.utf8.count <= maxNameLength else {
            throw Error.nameTooLong
        }

        if isAbsolute {
            name.append(".")
        }
        return name
    }

    public static func toUnicode(_ input: String) throws(Error) -> String {
        var name = ""
        var asciiLength = 0
        var labels: [String] = []
        let isAbsolute = try forEachLabel(of: input) { (label: Substring) throws(Error) in
            let isASCII = label.utf8.allSatisfy { $0 < 0x80 }
            let asciiLabel = try toLabelASCII(isASCII ? lowercase(label) : String(label))
            if asciiLength > 0 {
                asciiLength &+= 1
                name.append(".")
            }
            asciiLength &+= asciiLabel.utf8.count
            let unicodeLabel = try toLabelUnicode(asciiLabel)
            name += unicodeLabel
            labels.append(unicodeLabel)
        }

        try checkDirections(of: labels)

        guard asciiLength <= maxNameLength else {
            throw Error.nameTooLong
        }

        if isAbsolute {
            name.append(".")
        }
        return name
    }

    private static func forEachLabel(
        of input: String,
        _ body: (Substring) throws(Error) -> Void
    ) throws(Error) -> Bool {
        var rest = input[...]
        while let dot = rest.firstIndex(of: ".") {
            try body(rest[..<dot])
            rest = rest[dot...].dropFirst()
            if rest.isEmpty {
                return true
            }
        }
        try body(rest)
        return false
    }

    private static func checkDirections(of labels: [String]) throws(Error) {
        let labels = labels.map { IETF.RFC.`5893`.Label(codePoints(of: $0)) }
        guard labels.contains(where: { $0.isRightToLeft }) else { return }
        guard labels.allSatisfy({ $0.isValid }) else {
            throw Error.invalidLabel
        }
    }

    private static func lowercase(_ text: some StringProtocol) -> String {
        var result = ""
        for byte in text.utf8 {
            let lower = byte >= UInt8(ascii: "A") && byte <= UInt8(ascii: "Z") ? byte | 0x20 : byte
            result.unicodeScalars.append(Unicode.Scalar(lower))
        }
        return result
    }
}

extension IETF.RFC.`5890`.IDNA {

    private static func toLabelASCII(_ label: String) throws(Error) -> String {
        guard !label.isEmpty else {
            throw Error.emptyLabel
        }

        let normalized =
            label.utf8.allSatisfy({ $0 < 0x80 })
            ? label : String(decoding: label._nfcCodeUnits, as: UTF8.self)

        if normalized.allSatisfy({ $0.isASCII }) {

            guard normalized.utf8.count <= maxLabelLength else {
                throw Error.labelTooLong
            }
            let lowercased = lowercase(normalized)
            if lowercased.hasPrefix(acePrefix) {
                _ = try toLabelUnicode(lowercased)
                return lowercased
            }
            guard isLDH(lowercased) else {
                throw Error.invalidLabel
            }
            return lowercased
        }

        guard isValidULabel(normalized) else {
            throw Error.invalidLabel
        }

        let encoded: String
        do throws(Punycode.Error) {
            encoded = try Punycode.encode(normalized)
        } catch {
            throw Error.punycodeError(error)
        }

        let aLabel = acePrefix + encoded

        guard aLabel.utf8.count <= maxLabelLength else {
            throw Error.labelTooLong
        }

        return aLabel
    }

    private static func toLabelUnicode(_ label: String) throws(Error) -> String {
        guard label.hasPrefix(acePrefix) else {
            return label
        }

        let punycodePart = String(label.dropFirst(acePrefix.count))
        guard !punycodePart.isEmpty else {
            throw Error.invalidACEPrefix
        }

        let decoded: String
        do throws(Punycode.Error) {
            decoded = try Punycode.decode(punycodePart)
        } catch {
            throw Error.punycodeError(error)
        }

        let reencoded: String
        do throws(Error) {
            reencoded = try toLabelASCII(decoded)
        } catch .labelTooLong {
            throw Error.labelTooLong
        } catch {
            throw Error.invalidLabel
        }
        guard reencoded == label else {
            throw Error.invalidLabel
        }
        return decoded
    }

    private static func isLDH(_ label: String) -> Bool {
        label.utf8.allSatisfy(isLetterDigitHyphen)
            && !label.hasPrefix("-")
            && !label.hasSuffix("-")
    }

    private static func isLetterDigitHyphen(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
            UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "-"):
            return true

        default:
            return false
        }
    }

    private static func codePoints(of label: String) -> [Unicode.Scalar] {
        Array(label.unicodeScalars)
    }

    private static func isValidULabel(_ label: String) -> Bool {
        let scalars = codePoints(of: label)
        guard scalars.first != "-", scalars.last != "-" else {
            return false
        }
        guard !scalars.dropFirst(2).starts(with: ["-", "-"]) else {
            return false
        }
        switch scalars.first?.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark:
            return false

        default:
            break
        }
        return scalars.indices.allSatisfy { index in
            let scalar = scalars[index]
            switch IETF.RFC.`5892`.Value(scalar) {
            case .pvalid:
                return true

            case .contextj, .contexto:
                return IETF.RFC.`5892`.Rule(scalar)?.allows(at: index, in: scalars) == true

            case .disallowed, .unassigned:
                return false
            }
        }
    }
}

extension IETF.RFC.`5890`.IDNA {

    public static func isALabel(_ label: String) -> Bool {
        return label.lowercased().hasPrefix(acePrefix)
    }

    public static func isULabel(_ label: String) -> Bool {
        return !label.allSatisfy({ $0.isASCII }) && !isALabel(label)
    }

    public static func isNRLDHLabel(_ label: String) -> Bool {
        return label.allSatisfy({ $0.isASCII }) && !isALabel(label)
    }
}
