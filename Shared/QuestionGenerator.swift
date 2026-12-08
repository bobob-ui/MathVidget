import Foundation

/// Генерує випадкові питання з 4 варіантами відповіді.
enum QuestionGenerator {

    static func make(settings: QuizSettings) -> Question {
        let category = settings.categories.randomElement() ?? .arithmetic
        let d = settings.difficulty
        switch category {
        case .arithmetic:   return arithmetic(d)
        case .equations:    return equation(d)
        case .percents:     return percent(d)
        case .wordProblems: return wordProblem(d)
        case .theory:       return theory(d)
        }
    }

    // MARK: - Арифметика

    static func arithmetic(_ d: Difficulty) -> Question {
        let c = QuizCategory.arithmetic
        switch d {
        case .easy:
            switch r(0...2) {
            case 0:
                let a = r(1...20), b = r(1...20)
                return numeric(c, "\(a) + \(b) = ?", a + b, "\(a) + \(b) = \(a + b)")
            case 1:
                let a = r(5...30), b = r(1...a)
                return numeric(c, "\(a) − \(b) = ?", a - b, "\(a) − \(b) = \(a - b)")
            default:
                let a = r(2...9), b = r(2...9)
                return numeric(c, "\(a) × \(b) = ?", a * b, "\(a) × \(b) = \(a * b)",
                               traps: [a + b, a * (b - 1), a * (b + 1)])
            }
        case .medium:
            switch r(0...3) {
            case 0:
                let a = r(10...99), b = r(10...99)
                return numeric(c, "\(a) + \(b) = ?", a + b, "\(a) + \(b) = \(a + b)", traps: [a + b - 10, a + b + 10])
            case 1:
                let a = r(50...200), b = r(10...a)
                return numeric(c, "\(a) − \(b) = ?", a - b, "\(a) − \(b) = \(a - b)", traps: [a - b + 10, a - b - 10])
            case 2:
                let a = r(3...12), b = r(3...12)
                return numeric(c, "\(a) × \(b) = ?", a * b, "\(a) × \(b) = \(a * b)",
                               traps: [a * (b - 1), a * (b + 1), a + b])
            default:
                let b = r(2...12), q = r(2...12), a = b * q
                return numeric(c, "\(a) ÷ \(b) = ?", q, "\(b) × \(q) = \(a), тому \(a) ÷ \(b) = \(q)",
                               traps: [q + 1, q - 1, a - b])
            }
        case .hard:
            switch r(0...3) {
            case 0:
                let a = r(100...999), b = r(100...999)
                return numeric(c, "\(a) + \(b) = ?", a + b, "\(a) + \(b) = \(a + b)",
                               traps: [a + b - 100, a + b + 10, a + b - 10])
            case 1:
                let a = r(12...30), b = r(11...25)
                return numeric(c, "\(a) × \(b) = ?", a * b, "\(a) × \(b) = \(a * b)",
                               traps: [a * b + 10, a * b - a, a * b + b])
            case 2:
                let a = r(2...20), b = r(2...9), k = r(2...9)
                let ans = a + b * k
                return numeric(c, "\(a) + \(b) × \(k) = ?", ans,
                               "Спочатку множення: \(b) × \(k) = \(b * k), потім \(a) + \(b * k) = \(ans)",
                               traps: [(a + b) * k])
            default:
                let b = r(3...15), q = r(12...40), a = b * q
                return numeric(c, "\(a) ÷ \(b) = ?", q, "\(b) × \(q) = \(a), тому \(a) ÷ \(b) = \(q)",
                               traps: [q + 1, q - 1, q + 10])
            }
        }
    }

    // MARK: - Рівняння

    static func equation(_ d: Difficulty) -> Question {
        let c = QuizCategory.equations
        switch d {
        case .easy:
            if Bool.random() {
                let x = r(1...20), b = r(1...20), rhs = x + b
                return numeric(c, "Знайди x:\nx + \(b) = \(rhs)", x, "x = \(rhs) − \(b) = \(x)",
                               traps: [rhs + b])
            } else {
                let a = r(2...9), x = r(2...10), rhs = a * x
                return numeric(c, "Знайди x:\n\(a)x = \(rhs)", x, "x = \(rhs) ÷ \(a) = \(x)",
                               traps: [rhs - a])
            }
        case .medium:
            let a = r(2...9), x = r(-10...12)
            var b = r(-20...20); if b == 0 { b = 5 }
            let rhs = a * x + b
            return numeric(c, "Знайди x:\n\(term(a))\(signed(b)) = \(fmt(rhs))", x,
                           "\(a)x = \(fmt(rhs)) \(b > 0 ? "−" : "+") \(abs(b)) = \(fmt(a * x)), x = \(fmt(x))",
                           traps: [-x, (rhs + b) / a])
        case .hard:
            let a = r(3...9), k = r(1...(a - 1)), x = r(-12...12)
            var b = r(-20...20); if b == 0 { b = 7 }
            let dd = (a - k) * x + b
            return numeric(c, "Знайди x:\n\(term(a))\(signed(b)) = \(term(k))\(signed(dd))", x,
                           "(\(a) − \(k))x = \(fmt(dd)) − (\(fmt(b))) → \(a - k)x = \(fmt(dd - b)) → x = \(fmt(x))",
                           traps: [-x, x + 1])
        }
    }

    // MARK: - Відсотки

    static func percent(_ d: Difficulty) -> Question {
        let c = QuizCategory.percents
        switch d {
        case .easy:
            let p = [10, 20, 25, 50].randomElement()!
            let n = r(1...20) * 20
            let ans = n * p / 100
            return numeric(c, "\(p)% від \(n) = ?", ans, "\(n) × \(p) ÷ 100 = \(ans)", traps: [ans * 2, n - ans])
        case .medium:
            let p = [5, 15, 30, 35, 40, 60, 75].randomElement()!
            let n = r(1...20) * 100
            if Bool.random() {
                let ans = n * p / 100
                return numeric(c, "\(p)% від \(n) = ?", ans, "\(n) × \(p) ÷ 100 = \(ans)", traps: [ans * 10, n - ans])
            } else {
                let ans = n + n * p / 100
                return numeric(c, "Ціна \(n) грн зросла на \(p)%. Яка нова ціна?", ans,
                               "\(p)% від \(n) = \(n * p / 100); \(n) + \(n * p / 100) = \(ans)",
                               unit: " грн", traps: [n + p, n * p / 100])
            }
        case .hard:
            if Bool.random() {
                let b = [20, 25, 40, 50, 80, 200, 250, 400].randomElement()!
                let ps = stride(from: 5, through: 95, by: 5).filter { b * $0 % 100 == 0 }
                let p = ps.randomElement() ?? 50
                let a = b * p / 100
                return numeric(c, "Скільки відсотків становить \(a) від \(b)?", p,
                               "\(a) ÷ \(b) × 100 = \(p)%", unit: "%", traps: [100 - p, a])
            } else {
                let p = [10, 20, 50].randomElement()!
                let k = r(1...20)
                let n = 100 * k
                let ans = k * (10000 - p * p) / 100
                return numeric(c, "Ціну \(n) грн підвищили на \(p)%, а потім знизили на \(p)%. Яка ціна тепер?",
                               ans, "+\(p)%: \(k * (100 + p)) грн; −\(p)%: \(ans) грн. Відсотки рахуються від різних сум!",
                               unit: " грн", traps: [n])
            }
        }
    }

    // MARK: - Текстові задачі

    static func wordProblem(_ d: Difficulty) -> Question {
        let c = QuizCategory.wordProblems
        let m = [1, 3, 10][d.rawValue - 1]
        switch r(0...7) {
        case 0:
            let a = r(10...30) * m, b = r(1...(a / 2)), add = r(1...20) * m
            return numeric(c, "У кошику було \(a) \(pl(a, "яблуко", "яблука", "яблук")). Звідти взяли \(b), а потім доклали ще \(add). Скільки яблук тепер?",
                           a - b + add, "\(a) − \(b) + \(add) = \(a - b + add)", traps: [a + b + add, a - b - add])
        case 1:
            let v = r(4...12) * 10, t = d == .easy ? r(2...3) : r(2...6)
            return numeric(c, "Автомобіль їде зі швидкістю \(v) км/год. Яку відстань він проїде за \(t) год?",
                           v * t, "s = v × t = \(v) × \(t) = \(v * t) км", unit: " км", traps: [v + t, v * (t + 1)])
        case 2:
            let p = r(5...30) * (d == .hard ? 3 : 1), n = r(2...9)
            return numeric(c, "Один зошит коштує \(p) грн. Скільки треба заплатити за \(n) \(pl(n, "зошит", "зошити", "зошитів"))?",
                           p * n, "\(p) × \(n) = \(p * n) грн", unit: " грн", traps: [p + n, p * (n - 1)])
        case 3:
            let k = r(2...9), each = r(2...12) * (d == .hard ? 3 : 1), total = k * each
            return numeric(c, "\(total) \(pl(total, "цукерку", "цукерки", "цукерок")) розділили порівну між \(k) дітьми. Скільки отримав кожен?",
                           each, "\(total) ÷ \(k) = \(each)", traps: [total - k, each + 1])
        case 4:
            let a = r(2...12) * m, b = r(2...12) * m
            return numeric(c, "Прямокутник має сторони \(a) см і \(b) см. Яка його площа?",
                           a * b, "S = a × b = \(a) × \(b) = \(a * b) см²", unit: " см²", traps: [2 * (a + b), a + b])
        case 5:
            let mom = r(28...45), son = r(3...12), k = r(2...15)
            return numeric(c, "Мамі \(mom) \(pl(mom, "рік", "роки", "років")), а синові \(son). Скільки років буде мамі, коли синові виповниться \(son + k)?",
                           mom + k, "Мине \(k) р., тож мамі буде \(mom) + \(k) = \(mom + k)", traps: [mom + son + k, mom + son])
        case 6:
            let v = r(4...12) * 10 + (d == .hard ? r(1...9) : 0), t = r(2...5), dist = v * t
            return numeric(c, "Поїзд проїхав \(dist) км за \(t) год. Яка його середня швидкість?",
                           v, "v = s ÷ t = \(dist) ÷ \(t) = \(v) км/год", unit: " км/год", traps: [dist - t, v + 10])
        default:
            let n = r(2...6), p = r(10...60)
            return numeric(c, "Купили \(n) \(pl(n, "ручку", "ручки", "ручок")) по \(p) грн і заплатили купюрою 500 грн. Скільки решти?",
                           500 - n * p, "\(n) × \(p) = \(n * p); 500 − \(n * p) = \(500 - n * p) грн",
                           unit: " грн", traps: [500 - p, n * p])
        }
    }

    // MARK: - Тест на знання

    static func theory(_ d: Difficulty) -> Question {
        let c = QuizCategory.theory
        switch r(0...6) {
        case 0: // просте число
            let maxN = [30, 100, 200][d.rawValue - 1]
            let primes = (2...maxN).filter(isPrime).filter { $0 > 2 }
            let composites = Array(Set((9...maxN).filter { $0 % 2 == 1 && !isPrime($0) })).shuffled()
            let p = primes.randomElement()!
            return choice(c, "Яке з чисел просте?", "\(p)", composites.prefix(3).map { "\($0)" },
                          "\(p) ділиться лише на 1 і на себе")
        case 1: // квадрат / корінь
            let n = d == .hard ? r(11...25) : r(2...12)
            if Bool.random() {
                return numeric(c, "\(n)² = ?", n * n, "\(n) × \(n) = \(n * n)", traps: [2 * n, n * n + n])
            } else {
                return numeric(c, "√\(n * n) = ?", n, "\(n) × \(n) = \(n * n), тому √\(n * n) = \(n)", traps: [n * n / 2, 2 * n])
            }
        case 2: // степінь двійки
            let k = d == .easy ? r(2...5) : r(4...10)
            let v = 1 << k
            return numeric(c, "2\(superscript(k)) = ?", v, "2, помножене саме на себе \(k) разів = \(v)", traps: [2 * k, v / 2, v * 2])
        case 3: // найбільший десятковий дріб
            return largestDecimal()
        case 4: // ділимість
            let div = d == .hard ? [4, 9, 6].randomElement()! : [3, 5, 9].randomElement()!
            let range = d == .easy ? 10...99 : 100...999
            var right = r(range); while right % div != 0 { right += 1 }
            var wrong: [Int] = []
            while wrong.count < 3 {
                let w = r(range)
                if w % div != 0 && !wrong.contains(w) { wrong.append(w) }
            }
            return choice(c, "Яке число ділиться на \(div) без остачі?", "\(right)", wrong.map { "\($0)" },
                          "\(right) ÷ \(div) = \(right / div). \(divRule(div))")
        default: // факти
            let f = facts.randomElement()!
            return choice(c, f.q, f.a, f.w, f.e)
        }
    }

    private static let facts: [(q: String, a: String, w: [String], e: String)] = [
        ("Сума кутів трикутника дорівнює…", "180°", ["90°", "360°", "270°"], "У будь-якому трикутнику сума кутів — 180°"),
        ("Сума кутів чотирикутника дорівнює…", "360°", ["180°", "540°", "270°"], "Чотирикутник ділиться на 2 трикутники: 2 × 180° = 360°"),
        ("Скільки сторін у шестикутника?", "6", ["5", "7", "8"], "«Шести-» — шість сторін"),
        ("1 км = … м", "1000", ["100", "10 000", "500"], "Кіло- означає тисячу"),
        ("1 година = … секунд", "3600", ["360", "600", "6000"], "60 хв × 60 с = 3600 с"),
        ("Число π приблизно дорівнює…", "3,14", ["3,41", "2,71", "1,62"], "π ≈ 3,14159…"),
        ("Будь-яке ненульове число в степені 0 дорівнює…", "1", ["0", "самому числу", "−1"], "a⁰ = 1 для a ≠ 0"),
        ("Площа круга радіуса r:", "πr²", ["2πr", "πd", "r²"], "S = πr², а 2πr — це довжина кола"),
        ("Теорема Піфагора:", "a² + b² = c²", ["a + b = c", "a² − b² = c²", "2a + 2b = c"], "Сума квадратів катетів дорівнює квадрату гіпотенузи"),
        ("Скільки градусів має прямий кут?", "90°", ["180°", "45°", "60°"], "Прямий кут — 90°"),
        ("Яке число не є ні простим, ні складеним?", "1", ["2", "4", "9"], "1 має лише один дільник"),
        ("1 м² = … см²", "10 000", ["100", "1000", "100 000"], "100 см × 100 см = 10 000 см²"),
        ("Що більше: 0,3 чи 1/3?", "1/3", ["0,3", "Вони рівні", "Не можна порівняти"], "1/3 = 0,333…, що більше за 0,3"),
        ("Скільки ребер у куба?", "12", ["6", "8", "24"], "У куба 6 граней, 8 вершин і 12 ребер"),
    ]

    private static func largestDecimal() -> Question {
        for _ in 0..<50 {
            let a = r(1...8), b = r(1...9)
            let raw = ["0.\(a)", "0.\(a)\(b)", "0.\(a)0\(b)", "0.\(b)\(a)", "0.\(a + 1)", "0.0\(b)"].shuffled()
            var picked: [String] = []
            var values = Set<Double>()
            for s in raw {
                guard let v = Double(s), !values.contains(v) else { continue }
                values.insert(v); picked.append(s)
                if picked.count == 4 { break }
            }
            guard picked.count == 4 else { continue }
            let best = picked.max { Double($0)! < Double($1)! }!
            let show = { (s: String) in s.replacingOccurrences(of: ".", with: ",") }
            return choice(.theory, "Яке число найбільше?", show(best),
                          picked.filter { $0 != best }.map(show),
                          "Порівнюй розряди зліва направо: десяті, потім соті…")
        }
        return choice(.theory, "Яке число найбільше?", "0,5", ["0,45", "0,405", "0,05"], "Порівнюй розряди зліва направо")
    }

    // MARK: - Helpers

    static func numeric(_ cat: QuizCategory, _ text: String, _ answer: Int, _ explanation: String,
                        unit: String = "", traps: [Int] = []) -> Question {
        var wrong: [Int] = []
        for t in traps.shuffled() where t != answer && !wrong.contains(t) && (answer < 0 || t >= 0) && wrong.count < 2 {
            wrong.append(t)
        }
        let step = max(1, abs(answer) / 10)
        var offsets = [1, -1, 2, -2, 10, -10, step, -step, step * 2, -step * 2].shuffled()
        var guardCount = 0
        while wrong.count < 3 && guardCount < 200 {
            guardCount += 1
            let o = offsets.isEmpty ? r(3...30) * (Bool.random() ? 1 : -1) : offsets.removeFirst()
            let cand = answer + o
            if cand != answer && !wrong.contains(cand) && (answer < 0 || cand >= 0) {
                wrong.append(cand)
            }
        }
        return choice(cat, text, fmt(answer) + unit, wrong.map { fmt($0) + unit }, explanation)
    }

    static func choice(_ cat: QuizCategory, _ text: String, _ correct: String, _ wrong: [String], _ explanation: String) -> Question {
        var options = Array(wrong.filter { $0 != correct }.prefix(3)) + [correct]
        options.shuffle()
        let idx = options.firstIndex(of: correct) ?? 0
        return Question(category: cat, text: text, options: options, correctIndex: idx, explanation: explanation)
    }

    static func r(_ range: ClosedRange<Int>) -> Int { Int.random(in: range) }

    static func fmt(_ n: Int) -> String { n < 0 ? "−\(-n)" : "\(n)" }

    static func term(_ coef: Int) -> String { coef == 1 ? "x" : "\(coef)x" }

    static func signed(_ n: Int) -> String {
        if n > 0 { return " + \(n)" }
        if n < 0 { return " − \(-n)" }
        return ""
    }

    static func isPrime(_ n: Int) -> Bool {
        guard n >= 2 else { return false }
        if n < 4 { return true }
        if n % 2 == 0 { return false }
        var i = 3
        while i * i <= n { if n % i == 0 { return false }; i += 2 }
        return true
    }

    static func superscript(_ n: Int) -> String {
        let map: [Character: String] = ["0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴",
                                        "5": "⁵", "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹"]
        return String(n).map { map[$0] ?? String($0) }.joined()
    }

    /// Українські форми множини: 1 яблуко, 2 яблука, 5 яблук.
    static func pl(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
        let n10 = n % 10, n100 = n % 100
        if n10 == 1 && n100 != 11 { return one }
        if (2...4).contains(n10) && !(12...14).contains(n100) { return few }
        return many
    }

    static func divRule(_ d: Int) -> String {
        switch d {
        case 3: return "Ознака: сума цифр ділиться на 3."
        case 9: return "Ознака: сума цифр ділиться на 9."
        case 5: return "Ознака: закінчується на 0 або 5."
        case 4: return "Ознака: дві останні цифри утворюють число, що ділиться на 4."
        case 6: return "Ознака: ділиться і на 2, і на 3."
        default: return ""
        }
    }
}
