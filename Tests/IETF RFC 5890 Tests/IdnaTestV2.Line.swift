extension IdnaTestV2 {
    enum Line {
        case judged(Case)
        case illFormed
        case disallowed
    }
}

extension IdnaTestV2.Line {
    init(number: Int, fields: [String], excluded: [ClosedRange<UInt32>]) {
        guard
            let source = IdnaTestV2.text(fields[0]),
            let unicode = fields[1].isEmpty ? source : IdnaTestV2.text(fields[1]),
            let ascii = fields[3].isEmpty ? unicode : IdnaTestV2.text(fields[3])
        else {
            self = .illFormed
            return
        }
        guard !IdnaTestV2.holds(unicode, where: { scalar in excluded.contains { $0.contains(scalar.value) } }) else {
            self = .disallowed
            return
        }
        let unicodeFails = !fields[2].isEmpty && fields[2] != "[]"
        self = .judged(
            IdnaTestV2.Case(
                number: number,
                source: source,
                unicode: unicode,
                unicodeFails: unicodeFails,
                ascii: ascii,
                asciiFails: fields[4].isEmpty ? unicodeFails : fields[4] != "[]",
                statuses: Set((fields[2] + "," + fields[4]).split { "[], ".contains($0) }.map(String.init))
            )
        )
    }
}
