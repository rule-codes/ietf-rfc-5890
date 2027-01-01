extension IdnaTestV2 {
    enum Reason {
        case mapping
        case version
        case length
        case root
        case hyphens
        case unexplained
    }
}

extension IdnaTestV2.Reason {
    init(_ item: IdnaTestV2.Case) {
        self =
            if IdnaTestV2.holds(item.unicode, where: { $0.properties.generalCategory == .unassigned }) {
                .version
            } else if item.statuses == ["V2"] {
                .hyphens
            } else if !item.statuses.isEmpty, item.statuses.isSubset(of: ["A4_1", "A4_2"]), !item.fits {
                .length
            } else if item.statuses.isSubset(of: ["A4_2"]), item.unicode != item.source, !item.isTaken {
                .mapping
            } else if item.statuses == ["A4_2"], item.source.hasSuffix("."), !item.hasEmptyLabel {
                .root
            } else {
                .unexplained
            }
    }
}
