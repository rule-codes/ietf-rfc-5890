import Testing

@Suite struct `IdnaTestV2 Tests` {
    @Test
    func `every line that applies to IDNA2008 is judged as expected, but for the reasons counted here`() throws {
        var cases = 0
        var illFormed = 0
        var disallowed = 0
        var differences: [IdnaTestV2.Reason: [Int]] = [:]
        for line in try IdnaTestV2.lines() {
            switch line {
            case .judged(let item):
                cases += 1
                if !item.agrees { differences[IdnaTestV2.Reason(item), default: []].append(item.number) }

            case .illFormed:
                illFormed += 1

            case .disallowed:
                disallowed += 1
            }
        }
        #expect(
            differences.mapValues(\.count) == [
                .mapping: 168, .version: 9, .length: 44, .root: 29, .hyphens: 4,
            ],
            "\(differences)"
        )
        #expect(cases == 3369)
        #expect(illFormed == 2)
        #expect(disallowed == 3025)
    }
}
