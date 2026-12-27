import Testing

@Suite struct `IdnaTestV2 Tests` {
    static func listed(where isIncluded: (IdnaTestV2.Reason) -> Bool = { _ in true }) -> [Int] {
        IdnaTestV2.differences.filter { isIncluded($0.key) }.values.flatMap { $0 }
    }

    @Test
    func `every line that applies to IDNA2008 is judged as expected, or is listed as a difference`() throws {
        var cases = 0
        var illFormed = 0
        var disallowed = 0
        var differences: Set<Int> = []
        for line in try IdnaTestV2.lines() {
            switch line {
            case .judged(let item):
                cases += 1
                if !item.agrees { differences.insert(item.number) }

            case .illFormed:
                illFormed += 1

            case .disallowed:
                disallowed += 1
            }
        }
        let listed = Set(Self.listed())
        #expect(differences.subtracting(listed) == [])
        #expect(listed.subtracting(differences) == [])
        #expect(cases == 3369)
        #expect(illFormed == 2)
        #expect(disallowed == 3025)
    }

    @Test
    func `each line is listed once, under a reason`() {
        let numbers = Self.listed()
        #expect(numbers.count == Set(numbers).count)
        #expect(Set(IdnaTestV2.differences.keys) == Set(IdnaTestV2.Reason.allCases))
    }

    @Test
    func `the faults that are left are known in number`() {
        #expect(Self.listed(where: \.isFault).count == 1778)
    }
}
