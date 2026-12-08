import Foundation

/// Спільне сховище для застосунку і віджета (через App Group).
final class QuizStore {
    static let shared = QuizStore()

    private let defaults: UserDefaults = UserDefaults(suiteName: AppGroup.id) ?? .standard
    private let stateKey = "quiz.state"
    private let settingsKey = "quiz.settings"

    var state: QuizState {
        get { load(stateKey) ?? QuizState() }
        set { save(newValue, stateKey) }
    }

    var settings: QuizSettings {
        get { load(settingsKey) ?? QuizSettings() }
        set { save(newValue, settingsKey) }
    }

    /// Гарантує, що є актуальне питання. Якщо питання без відповіді висить довше
    /// за `maxAge` (у безкінечному режимі) — підкидає нове.
    @discardableResult
    func ensureQuestion(maxAge: TimeInterval = 60 * 60) -> QuizState {
        var s = state
        let mode = settings.mode
        if s.question == nil || (mode == .test && s.testNumber == 0) {
            makeNewQuestion(&s)
        } else if mode == .endless, !s.isAnswered, Date().timeIntervalSince(s.createdAt) > maxAge {
            makeNewQuestion(&s)
        }
        state = s
        return s
    }

    func answer(_ index: Int) {
        var s = state
        guard let q = s.question, !s.isAnswered, q.options.indices.contains(index) else { return }
        s.selectedIndex = index
        s.totalAnswered += 1
        if index == q.correctIndex {
            s.totalCorrect += 1
            s.streak += 1
            s.bestStreak = max(s.bestStreak, s.streak)
            if settings.mode == .test { s.testScore += 1 }
        } else {
            s.streak = 0
        }
        if settings.mode == .test, s.testNumber >= QuizSettings.testLength {
            s.testFinished = true
        }
        state = s
    }

    func next() {
        var s = state
        if settings.mode == .test, s.testFinished {
            resetTest(&s)
        }
        makeNewQuestion(&s)
        state = s
    }

    /// Викликати після зміни налаштувань.
    func restart() {
        var s = state
        resetTest(&s)
        makeNewQuestion(&s)
        state = s
    }

    func resetStats() {
        var s = state
        s.totalAnswered = 0
        s.totalCorrect = 0
        s.streak = 0
        s.bestStreak = 0
        resetTest(&s)
        makeNewQuestion(&s)
        state = s
    }

    // MARK: - Private

    private func resetTest(_ s: inout QuizState) {
        s.testNumber = 0
        s.testScore = 0
        s.testFinished = false
    }

    private func makeNewQuestion(_ s: inout QuizState) {
        let set = settings
        s.question = QuestionGenerator.make(settings: set)
        s.selectedIndex = nil
        s.createdAt = .now
        if set.mode == .test { s.testNumber += 1 }
    }

    private func load<T: Decodable>(_ key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }
}
