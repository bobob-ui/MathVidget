import Foundation

/// ⚠️ Заміни на свій App Group (має збігатися в обох таргетах: App і Widget).
enum AppGroup {
    static let id = "group.com.example.mathwidget"
}

enum QuizCategory: String, Codable, CaseIterable, Identifiable {
    case arithmetic, equations, percents, wordProblems, theory

    var id: String { rawValue }

    var title: String {
        switch self {
        case .arithmetic:   return "Арифметика"
        case .equations:    return "Рівняння"
        case .percents:     return "Відсотки"
        case .wordProblems: return "Задачі"
        case .theory:       return "Тест на знання"
        }
    }

    var emoji: String {
        switch self {
        case .arithmetic:   return "➕"
        case .equations:    return "𝑥"
        case .percents:     return "%"
        case .wordProblems: return "📖"
        case .theory:       return "🧠"
        }
    }
}

enum Difficulty: Int, Codable, CaseIterable, Identifiable {
    case easy = 1, medium, hard
    var id: Int { rawValue }
    var title: String {
        switch self {
        case .easy:   return "Легко"
        case .medium: return "Середньо"
        case .hard:   return "Складно"
        }
    }
}

enum QuizMode: String, Codable, CaseIterable, Identifiable {
    case endless, test
    var id: String { rawValue }
    var title: String {
        switch self {
        case .endless: return "Безкінечний"
        case .test:    return "Тест з \(QuizSettings.testLength) питань"
        }
    }
}

struct Question: Codable, Equatable {
    var category: QuizCategory
    var text: String
    var options: [String]
    var correctIndex: Int
    var explanation: String
}

struct QuizSettings: Codable, Equatable {
    static let testLength = 10

    var difficulty: Difficulty = .medium
    var categories: Set<QuizCategory> = Set(QuizCategory.allCases)
    var mode: QuizMode = .endless
}

struct QuizState: Codable, Equatable {
    var question: Question?
    var selectedIndex: Int?
    var createdAt: Date = .now

    // Статистика
    var totalAnswered = 0
    var totalCorrect = 0
    var streak = 0
    var bestStreak = 0

    // Режим тесту
    var testNumber = 0
    var testScore = 0
    var testFinished = false

    var isAnswered: Bool { selectedIndex != nil }
    var lastAnswerCorrect: Bool {
        guard let q = question, let s = selectedIndex else { return false }
        return s == q.correctIndex
    }
}
