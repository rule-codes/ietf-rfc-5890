extension IdnaTestV2 {
    enum Reason: String, CaseIterable {
        case table = "The package has no table of the code points that RFC 5892 permits, so it takes a label that IDNA2008 disallows."
        case context = "The package does not apply the contextual rules of RFC 5892 appendix A."
        case bidi = "The package does not apply the rule of RFC 5893 for right-to-left labels."
        case mapping = "UTS #46 maps the source first (case, width, other full stops, ignored code points); IDNA2008 has no mapping, and the package takes as written what it would disallow."
        case dropped = "The source holds a code point that UTS #46 drops and IDNA2008 disallows, so refusing it is right."
        case length = "IDNA2008 holds a label to 63 octets and a name to 253 in ASCII form (RFC 5890 section 2.3.2.1), and UTS #46 ToUnicode does not."
        case root = "The package keeps the root label of an absolute name (RFC 1034 section 3.1), which UTS #46 refuses when it verifies DNS lengths."
        case hyphens = "RFC 5891 section 4.2.3.1 refuses hyphens in the third and fourth places of a U-label only, not of an ASCII label."
    }
}

extension IdnaTestV2.Reason {
    var isFault: Bool {
        switch self {
        case .table, .context, .bidi, .mapping: true
        case .dropped, .length, .root, .hyphens: false
        }
    }
}
