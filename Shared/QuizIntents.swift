import AppIntents
import WidgetKit

/// Натискання на варіант відповіді прямо у віджеті (iOS 17+).
struct AnswerIntent: AppIntent {
    static var title: LocalizedStringResource = "Відповісти"
    static var isDiscoverable: Bool = false

    @Parameter(title: "Варіант")
    var index: Int

    init() {}
    init(index: Int) { self.index = index }

    func perform() async throws -> some IntentResult {
        QuizStore.shared.answer(index)
        return .result()
    }
}

/// Кнопка «Далі» / «Новий тест».
struct NextQuestionIntent: AppIntent {
    static var title: LocalizedStringResource = "Наступне питання"
    static var isDiscoverable: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        QuizStore.shared.next()
        return .result()
    }
}
