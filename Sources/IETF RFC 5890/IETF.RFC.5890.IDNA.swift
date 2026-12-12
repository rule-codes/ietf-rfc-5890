public import IETF_RFC
import IETF_RFC_3492

extension IETF.RFC.`5890` {

    @frozen public enum IDNA {}
}

extension IETF.RFC.`5890`.IDNA {

    public static let acePrefix = "xn--"

    public static let maxLabelLength = 63

    public static let maxNameLength = 253
}

extension IETF.RFC.`5890`.IDNA {

    public static func toASCII(_ input: String) throws(Error) -> String {
        var name = ""
        let isAbsolute = try forEachLabel(of: input) { (label: Substring) throws(Error) in
            let asciiLabel = try toLabelASCII(String(label))
            if !name.isEmpty {
                name.append(".")
            }
            name += asciiLabel
        }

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
        let isAbsolute = try forEachLabel(of: input) { (label: Substring) throws(Error) in
            let asciiLabel = try toLabelASCII(lowercase(label))
            if asciiLength > 0 {
                asciiLength += 1
                name.append(".")
            }
            asciiLength += asciiLabel.utf8.count
            name += try toLabelUnicode(asciiLabel)
        }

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
        var start = input.startIndex
        while let dot = input[start...].firstIndex(of: ".") {
            try body(input[start..<dot])
            start = input.index(after: dot)
            if start == input.endIndex {
                return true
            }
        }
        try body(input[start...])
        return false
    }

    private static func lowercase(_ text: some StringProtocol) -> String {
        guard text.utf8.allSatisfy({ $0 < 0x80 }) else {
            return text.lowercased()
        }
        var result = ""
        for byte in text.utf8 {
            let lower = byte >= UInt8(ascii: "A") && byte <= UInt8(ascii: "Z") ? byte + 0x20 : byte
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
        guard !label.isEmpty else {
            throw Error.emptyLabel
        }

        let lowercased = lowercase(label)
        if lowercased.hasPrefix(acePrefix) {

            guard lowercased.utf8.count <= maxLabelLength else {
                throw Error.labelTooLong
            }

            let punycodeStart = lowercased.index(lowercased.startIndex, offsetBy: acePrefix.count)
            let punycodePart = String(lowercased[punycodeStart...])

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

            guard reencoded == lowercased else {
                throw Error.invalidLabel
            }

            return decoded
        }

        guard isLDH(lowercased) else {
            throw Error.invalidLabel
        }

        return lowercased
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

    private static func isLetterDigitHyphen(_ scalar: Unicode.Scalar) -> Bool {
        scalar.isASCII && isLetterDigitHyphen(UInt8(scalar.value))
    }

    private static func isValidULabel(_ label: String) -> Bool {
        // swift-linter:disable:next string utf8 scanning
        // REASON: RFC 5890 defines a U-label over Unicode code points: its hyphen positions and its leading combining mark are code points, and a mark is read from the general category.
        let scalars = Array(label.unicodeScalars)
        guard let first = scalars.first, let last = scalars.last else {
            return false
        }
        guard first != "-", last != "-" else {
            return false
        }
        guard scalars.count < 4 || scalars[2] != "-" || scalars[3] != "-" else {
            return false
        }
        switch first.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark:
            return false

        default:
            break
        }
        return scalars.allSatisfy { !$0.isASCII || isLetterDigitHyphen($0) }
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
