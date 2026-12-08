import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Timeline

struct QuizEntry: TimelineEntry {
    let date: Date
    let state: QuizState
    let settings: QuizSettings

    static var sample: QuizEntry {
        var s = QuizState()
        s.question = Question(category: .arithmetic, text: "7 × 8 = ?",
                              options: ["54", "56", "48", "63"], correctIndex: 1,
                              explanation: "7 × 8 = 56")
        s.streak = 3
        return QuizEntry(date: .now, state: s, settings: QuizSettings())
    }
}

struct QuizProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuizEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (QuizEntry) -> Void) {
        completion(context.isPreview ? .sample : current())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuizEntry>) -> Void) {
        // Раз на 30 хв віджет оновлюється; питання без відповіді старше 1 год замінюється новим.
        let next = Date().addingTimeInterval(30 * 60)
        completion(Timeline(entries: [current()], policy: .after(next)))
    }

    private func current() -> QuizEntry {
        let store = QuizStore.shared
        let state = store.ensureQuestion()
        return QuizEntry(date: .now, state: state, settings: store.settings)
    }
}

// MARK: - Widget

@main
struct MathWidgetBundle: WidgetBundle {
    var body: some Widget {
        MathQuizWidget()
    }
}

struct MathQuizWidget: Widget {
    let kind = "MathQuizWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuizProvider()) { entry in
            QuizWidgetView(entry: entry)
        }
        .configurationDisplayName("Математика")
        .description("Випадкові задачі й тести — відповідай прямо на віджеті.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Colors

enum Palette {
    static let bgTop = Color(red: 0.24, green: 0.20, blue: 0.62)
    static let bgBottom = Color(red: 0.11, green: 0.09, blue: 0.35)
    static let option = Color.white.opacity(0.16)
    static let correct = Color(red: 0.18, green: 0.72, blue: 0.40)
    static let wrong = Color(red: 0.90, green: 0.27, blue: 0.30)
    static let accent = Color(red: 1.0, green: 0.78, blue: 0.25)
}

// MARK: - Views

struct QuizWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: QuizEntry

    var body: some View {
        content
            .foregroundStyle(.white)
            .containerBackground(for: .widget) {
                LinearGradient(colors: [Palette.bgTop, Palette.bgBottom],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            }
    }

    @ViewBuilder
    private var content: some View {
        let s = entry.state
        if entry.settings.mode == .test && s.testFinished {
            TestResultView(state: s, compact: family == .systemSmall)
        } else if let q = s.question {
            if s.isAnswered && family != .systemLarge {
                FeedbackView(question: q, state: s, family: family)
            } else {
                QuestionView(question: q, state: s, settings: entry.settings, family: family)
            }
        } else {
            Text("Відкрий застосунок 🙂")
        }
    }
}

struct HeaderView: View {
    let question: Question
    let state: QuizState
    let settings: QuizSettings
    let compact: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(compact ? question.category.emoji : "\(question.category.emoji) \(question.category.title)")
                .font(.caption2.weight(.bold))
                .opacity(0.8)
            Spacer(minLength: 0)
            if settings.mode == .test {
                Text("\(state.testNumber)/\(QuizSettings.testLength)")
                    .font(.caption2.weight(.bold).monospacedDigit())
                    .foregroundStyle(Palette.accent)
            } else if state.streak > 0 {
                Text("🔥\(state.streak)")
                    .font(.caption2.weight(.bold).monospacedDigit())
            }
        }
    }
}

struct QuestionView: View {
    let question: Question
    let state: QuizState
    let settings: QuizSettings
    let family: WidgetFamily

    private var isSmall: Bool { family == .systemSmall }
    private var isLarge: Bool { family == .systemLarge }

    var body: some View {
        VStack(alignment: .leading, spacing: isSmall ? 6 : 8) {
            HeaderView(question: question, state: state, settings: settings, compact: isSmall)

            Text(question.text)
                .font(.system(size: isSmall ? 15 : (isLarge ? 22 : 17), weight: .bold, design: .rounded))
                .lineLimit(isLarge ? 5 : 3)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)

            optionsGrid
                .frame(maxHeight: isLarge ? 200 : .infinity)

            if isLarge {
                largeFooter
            }
        }
    }

    private var optionsGrid: some View {
        VStack(spacing: 6) {
            ForEach(0..<2, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(0..<2, id: \.self) { col in
                        let i = row * 2 + col
                        if i < question.options.count {
                            optionCell(i)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func optionCell(_ i: Int) -> some View {
        let label = OptionLabel(text: question.options[i], color: color(for: i), small: isSmall)
        if state.isAnswered {
            label
        } else {
            Button(intent: AnswerIntent(index: i)) { label }
                .buttonStyle(.plain)
        }
    }

    private func color(for i: Int) -> Color {
        guard let sel = state.selectedIndex else { return Palette.option }
        if i == question.correctIndex { return Palette.correct }
        if i == sel { return Palette.wrong }
        return Palette.option.opacity(0.5)
    }

    @ViewBuilder
    private var largeFooter: some View {
        if state.isAnswered {
            VStack(alignment: .leading, spacing: 6) {
                Text(state.lastAnswerCorrect ? "✅ Правильно!" : "❌ Неправильно")
                    .font(.headline)
                Text(question.explanation)
                    .font(.caption)
                    .opacity(0.85)
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                NextButton(title: "Далі")
            }
        } else {
            Spacer(minLength: 0)
            StatsLine(state: state)
        }
    }
}

struct OptionLabel: View {
    let text: String
    let color: Color
    let small: Bool

    var body: some View {
        Text(text)
            .font(.system(size: small ? 14 : 16, weight: .semibold, design: .rounded))
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(color, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct NextButton: View {
    let title: String

    var body: some View {
        Button(intent: NextQuestionIntent()) {
            HStack(spacing: 4) {
                Text(title)
                Image(systemName: "arrow.right")
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(Palette.bgBottom)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity)
            .background(Palette.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct StatsLine: View {
    let state: QuizState

    var body: some View {
        HStack {
            Text("✔︎ \(state.totalCorrect)/\(state.totalAnswered)")
            Spacer()
            Text("🏆 рекорд серії: \(state.bestStreak)")
        }
        .font(.caption2.weight(.semibold).monospacedDigit())
        .opacity(0.75)
    }
}

/// Екран після відповіді для малого й середнього віджета.
struct FeedbackView: View {
    let question: Question
    let state: QuizState
    let family: WidgetFamily

    var body: some View {
        let ok = state.lastAnswerCorrect
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(ok ? "✅ Правильно!" : "❌ Не зовсім")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Spacer(minLength: 0)
                if state.streak > 1 { Text("🔥\(state.streak)").font(.caption.bold()) }
            }

            if !ok {
                Text("Відповідь: \(question.options[question.correctIndex])")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.accent)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }

            if family == .systemMedium {
                Text(question.explanation)
                    .font(.caption)
                    .opacity(0.85)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }

            Spacer(minLength: 0)
            NextButton(title: "Далі")
        }
    }
}

struct TestResultView: View {
    let state: QuizState
    let compact: Bool

    private var emoji: String {
        let ratio = Double(state.testScore) / Double(QuizSettings.testLength)
        switch ratio {
        case 0.9...: return "🏆"
        case 0.7..<0.9: return "🎉"
        case 0.5..<0.7: return "👍"
        default: return "💪"
        }
    }

    var body: some View {
        VStack(spacing: compact ? 4 : 8) {
            Text("Тест завершено \(emoji)")
                .font(.system(size: compact ? 14 : 18, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
            Text("\(state.testScore) / \(QuizSettings.testLength)")
                .font(.system(size: compact ? 30 : 44, weight: .heavy, design: .rounded).monospacedDigit())
                .foregroundStyle(Palette.accent)
            if !compact {
                Text(state.lastAnswerCorrect ? "Остання відповідь правильна ✅" : "Остання відповідь неправильна ❌")
                    .font(.caption)
                    .opacity(0.8)
            }
            Spacer(minLength: 0)
            NextButton(title: "Новий тест")
        }
    }
}

// MARK: - Previews

#Preview(as: .systemSmall) {
    MathQuizWidget()
} timeline: {
    QuizEntry.sample
}

#Preview(as: .systemMedium) {
    MathQuizWidget()
} timeline: {
    QuizEntry.sample
}

#Preview(as: .systemLarge) {
    MathQuizWidget()
} timeline: {
    QuizEntry.sample
}
