import ExamCore
import Testing

@Test func standardAdultExamDurations() {
    #expect(ExamModule.lesen.durationMinutes == 65)
    #expect(ExamModule.hoeren.durationMinutes == 40)
    #expect(ExamModule.schreiben.durationMinutes == 75)
    #expect(ExamModule.sprechen.durationMinutes == 15)
    #expect(ExamModule.sprechen.preparationMinutes == 15)
}

@Test func officialPartStructure() {
    #expect(ExamModule.allCases.count == 4)
    #expect(ExamModule.lesen.partCount == 5)
    #expect(ExamModule.hoeren.partCount == 4)
    #expect(ExamModule.schreiben.partCount == 2)
    #expect(ExamModule.sprechen.partCount == 2)
    #expect(ExamModule.allCases.filter { $0 != .sprechen }.allSatisfy { $0.preparationMinutes == 0 })
}
