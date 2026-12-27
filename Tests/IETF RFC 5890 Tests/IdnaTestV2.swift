import Foundation

enum IdnaTestV2 {
    static let repository = "https://github.com/unicode-org/unicodetools"
    static let commit = "243a758f24ad7d9a900235c580d3ac97de8668e8"
    static let version = "18.0.0, unicodetools/data/idna/18.0.0"
    static let licence = "Unicode License V3, a copy in Fixtures/Unicode LICENSE"
}

extension IdnaTestV2 {
    static func file(_ name: String) throws -> [String.UTF8View.SubSequence] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/" + name)
        let text = try String(contentsOf: url, encoding: .utf8)
        return text.utf8.split(separator: UInt8(ascii: "\n"), omittingEmptySubsequences: false)
    }

    static func fields(_ line: String.UTF8View.SubSequence) -> [String] {
        line.prefix { $0 != UInt8(ascii: "#") }
            .split(separator: UInt8(ascii: ";"), omittingEmptySubsequences: false)
            .map { String(decoding: $0, as: UTF8.self).trimmingCharacters(in: .whitespaces) }
    }

    static func excluded() throws -> [ClosedRange<UInt32>] {
        try file("IdnaMappingTable.txt").compactMap { line in
            let fields = fields(line)
            guard fields.count > 3, fields[3] == "NV8" || fields[3] == "XV8" else { return nil }
            let bounds = fields[0].split(separator: ".").compactMap { UInt32($0, radix: 16) }
            guard let first = bounds.first, let last = bounds.last else { return nil }
            return first...last
        }
    }

    static func lines() throws -> [Line] {
        let excluded = try excluded()
        return try file("IdnaTestV2.txt").enumerated().compactMap { offset, line in
            let fields = fields(line)
            guard fields.count > 6 else { return nil }
            return Line(number: offset + 1, fields: fields, excluded: excluded)
        }
    }

    static func holds(_ text: String, where isWanted: (Unicode.Scalar) -> Bool) -> Bool {
        text.unicodeScalars.contains(where: isWanted)
    }

    static func text(_ field: String) -> String? {
        guard field != "\"\"" else { return "" }
        var result = String.UnicodeScalarView()
        var rest = field.unicodeScalars[...]
        while let scalar = rest.popFirst() {
            guard scalar == "\\", let form = rest.popFirst() else {
                result.append(scalar)
                continue
            }
            let digits: Substring.UnicodeScalarView
            if form == "x" {
                digits = rest.dropFirst().prefix { $0 != "}" }
                rest = rest.dropFirst(digits.count + 2)
            } else {
                digits = rest.prefix(4)
                rest = rest.dropFirst(4)
            }
            guard let value = UInt32(String(digits), radix: 16), let escaped = Unicode.Scalar(value) else { return nil }
            result.append(escaped)
        }
        return String(result)
    }
}
