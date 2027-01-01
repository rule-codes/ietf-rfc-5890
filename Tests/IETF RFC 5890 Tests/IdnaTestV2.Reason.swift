extension IdnaTestV2 {
    enum Reason: String, CaseIterable {
        case mapping = "UTS #46 maps the source first (case, width, other full stops, ignored code points); IDNA2008 has no mapping, so the package refuses what UTS #46 would map away."
        case dropped = "The source holds a code point that UTS #46 drops and IDNA2008 disallows, so refusing it is right."
        case version =
            "The source holds a code point of Unicode 18.0 that the tables of the Swift standard library do not yet assign, and IDNA2008 refuses an unassigned code point (RFC 5892 section 2.10)."
        case length = "IDNA2008 holds a label to 63 octets and a name to 253 in ASCII form (RFC 5890 section 2.3.2.1), and UTS #46 ToUnicode does not."
        case root = "The package keeps the root label of an absolute name (RFC 1034 section 3.1), which UTS #46 refuses when it verifies DNS lengths."
        case hyphens = "RFC 5891 section 4.2.3.1 refuses hyphens in the third and fourth places of a U-label only, not of an ASCII label."
    }
}
