import SwiftUI
import WidgetKit

@main
struct MathWidgetApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var settings = QuizStore.shared.settings
    @State private var state = QuizStore.shared.ensureQuestion()
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Спробуй тут") {
                    questionCard
                }

                Section("Статистика") {
                    LabeledContent("Відповідей", value: "\(state.totalAnswered)")
                    LabeledContent("Правильних", value: "\(state.totalCorrect) (\(accuracy)%)")
                    LabeledContent("Поточна серія", value: "🔥 \(state.streak)")
                    LabeledContent("Рекорд серії", value: "🏆 \(state.bestStreak)")
                    Button("Скинути статистику", role: .destructive) { confirmReset = true }
                }

                Section("Режим") {
                    Picker("Режим", selection: $settings.mode) {
                        ForEach(QuizMode.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section("Складність") {
                    Picker("Складність", selection: $settings.difficulty) {
                        ForEach(Difficulty.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Теми") {
                    ForEach(QuizCategory.allCases) { cat in
                        Toggle("\(cat.emoji)  \(cat.title)", isOn: binding(for: cat))
                    }
                }

                Section("Як додати віджет") {
                    Text("1. Затисни порожнє місце на головному екрані.\n2. Натисни «Редагувати» → «Додати віджет».\n3. Знайди «Математика» і вибери розмір.\n4. Відповідай, натискаючи варіанти прямо на віджеті!")
                        .font(.callout)
                }
            }
            .navigationTitle("Математика 🧮")
            .confirmationDialog("Скинути всю статистику?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Скинути", role: .destructive) {
                    QuizStore.shared.resetStats()
                    refresh()
                }
            }
        }
        .onChange(of: settings) { _, newValue in
            if newValue.categories.isEmpty {
                settings.categories = [.arithmetic] // хоча б одна тема
                return
            }
            QuizStore.shared.settings = newValue
            QuizStore.shared.restart()
            refresh()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { state = QuizStore.shared.ensureQuestion() }
        }
    }

    // MARK: - Question card

    @ViewBuilder
    private var questionCard: some View {
        if settings.mode == .test && state.testFinished {
            VStack(spacing: 8) {
                Text("Тест завершено: \(state.testScore) / \(QuizSettings.testLength)")
                    .font(.headline)
                Button("Новий тест") { QuizStore.shared.next(); refresh() }
                    .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity)
        } else if let q = state.question {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("\(q.category.emoji) \(q.category.title)")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Spacer()
                    if settings.mode == .test {
                        Text("\(state.testNumber)/\(QuizSettings.testLength)")
                            .font(.caption.bold())
                    }
                }
                Text(q.text).font(.title3.bold())

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(q.options.indices, id: \.self) { i in
                        Button {
                            QuizStore.shared.answer(i)
                            refresh()
                        } label: {
                            Text(q.options[i])
                                .font(.body.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(color(i, q), in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .disabled(state.isAnswered)
                    }
                }

                if state.isAnswered {
                    Text(state.lastAnswerCorrect ? "✅ Правильно!" : "❌ Правильна відповідь: \(q.options[q.correctIndex])")
                        .font(.headline)
                    Text(q.explanation).font(.callout).foregroundStyle(.secondary)
                    Button("Далі →") { QuizStore.shared.next(); refresh() }
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func color(_ i: Int, _ q: Question) -> Color {
        guard let sel = state.selectedIndex else { return Color.accentColor.opacity(0.15) }
        if i == q.correctIndex { return .green.opacity(0.35) }
        if i == sel { return .red.opacity(0.35) }
        return Color.gray.opacity(0.12)
    }

    // MARK: - Helpers

    private var accuracy: Int {
        state.totalAnswered == 0 ? 0 : state.totalCorrect * 100 / state.totalAnswered
    }

    private func refresh() {
        state = QuizStore.shared.state
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func binding(for cat: QuizCategory) -> Binding<Bool> {
        Binding(
            get: { settings.categories.contains(cat) },
            set: { on in
                if on { settings.categories.insert(cat) } else { settings.categories.remove(cat) }
            }
        )
    }
}
