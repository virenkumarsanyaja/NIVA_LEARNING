import Foundation

enum QuestionBank {
    static func questions(
        for category: LearningCategory,
        grade: GradeLevel,
        complexityTier: Int = 1,
        count: Int = 8
    ) -> [QuizQuestion] {
        let tier = min(max(complexityTier, 1), 3)
        let nextGrade = GradeLevel(rawValue: min(grade.rawValue + 1, GradeLevel.class5.rawValue)) ?? grade

        switch category {
        case .maths:
            let curated = curatedMaths(for: grade)
            let stretch = tier >= 2 && nextGrade != grade ? Array(curatedMaths(for: nextGrade).shuffled().prefix(tier - 1)) : []
            let generated = generateMathsQuestions(for: grade, tier: tier, count: max(count, 8))
            return Array((curated + stretch + generated).shuffled().prefix(count))

        case .english:
            let base = curatedEnglish(for: grade)
            let stretch = tier >= 2 && nextGrade != grade ? Array(curatedEnglish(for: nextGrade).shuffled().prefix(tier)) : []
            return Array((base + stretch).shuffled().prefix(count))

        case .evs:
            let base = curatedEVS(for: grade)
            let stretch = tier >= 2 && nextGrade != grade ? Array(curatedEVS(for: nextGrade).shuffled().prefix(tier)) : []
            return Array((base + stretch).shuffled().prefix(count))

        case .funGames:
            return []
        }
    }

    // MARK: - Dynamic Maths Generator (Includes Before/After Numbers + Arithmetic)

    private static func generateMathsQuestions(for grade: GradeLevel, tier: Int, count: Int) -> [QuizQuestion] {
        var result: [QuizQuestion] = []
        let emojis = ["🍎", "⭐️", "🦋", "🎈", "🍓", "🐥"]

        for i in 0..<count {
            // Include Before & After number questions regularly for KG–Class 3 (and scaled up for 4–5)
            if i % 3 == 0 {
                result.append(makeBeforeAfterQuestion(for: grade, tier: tier))
                continue
            }

            switch grade {
            case .kg:
                let maxCount = tier == 1 ? 6 : (tier == 2 ? 9 : 12)
                let n = Int.random(in: 2...maxCount)
                let item = emojis.randomElement() ?? "🍎"
                let visual = String(repeating: item + " ", count: n).trimmingCharacters(in: .whitespaces)
                result.append(makeNumericQuestion(
                    grade: .kg,
                    prompt: "Count the items! How many are there?",
                    visualCue: visual,
                    answer: n,
                    range: 1...(maxCount + 2),
                    explanation: "Let's count together: there are \(n) \(item)!"
                ))

            case .class1:
                let maxVal = tier == 1 ? 7 : (tier == 2 ? 12 : 18)
                let a = Int.random(in: 2...maxVal)
                let b = Int.random(in: 1...maxVal)
                if Bool.random() {
                    result.append(makeNumericQuestion(
                        grade: .class1,
                        prompt: "What is \(a) + \(b)?",
                        visualCue: "🧮",
                        answer: a + b,
                        range: 2...(maxVal * 2 + 2),
                        explanation: "\(a) plus \(b) equals \(a + b)."
                    ))
                } else {
                    let big = max(a, b) + Int.random(in: 1...4)
                    let small = min(a, b)
                    result.append(makeNumericQuestion(
                        grade: .class1,
                        prompt: "What is \(big) - \(small)?",
                        visualCue: "➖",
                        answer: big - small,
                        range: 0...(maxVal + 4),
                        explanation: "Take \(small) away from \(big) and you get \(big - small)."
                    ))
                }

            case .class2:
                let upper = tier == 1 ? 35 : (tier == 2 ? 60 : 85)
                if Bool.random() {
                    let a = Int.random(in: 12...upper)
                    let b = Int.random(in: 11...upper)
                    result.append(makeNumericQuestion(
                        grade: .class2,
                        prompt: "Add: \(a) + \(b) = ?",
                        visualCue: "➕",
                        answer: a + b,
                        range: 20...(upper * 2 + 10),
                        explanation: "\(a) + \(b) = \(a + b)."
                    ))
                } else {
                    let maxFactor = tier == 1 ? 4 : (tier == 2 ? 6 : 8)
                    let a = Int.random(in: 2...maxFactor)
                    let b = Int.random(in: 2...9)
                    result.append(makeNumericQuestion(
                        grade: .class2,
                        prompt: "Multiply: \(a) × \(b) = ?",
                        visualCue: "✖️",
                        answer: a * b,
                        range: 4...(maxFactor * 10),
                        explanation: "\(a) groups of \(b) make \(a * b)."
                    ))
                }

            case .class3:
                let maxTable = tier == 1 ? 8 : (tier == 2 ? 12 : 15)
                let a = Int.random(in: 3...maxTable)
                let b = Int.random(in: 3...12)
                if Bool.random() {
                    result.append(makeNumericQuestion(
                        grade: .class3,
                        prompt: "What is \(a) × \(b)?",
                        visualCue: "✖️",
                        answer: a * b,
                        range: 9...(maxTable * 12 + 5),
                        explanation: "\(a) times \(b) is \(a * b)."
                    ))
                } else {
                    let product = a * b
                    result.append(makeNumericQuestion(
                        grade: .class3,
                        prompt: "Divide: \(product) ÷ \(a) = ?",
                        visualCue: "➗",
                        answer: b,
                        range: 2...16,
                        explanation: "Since \(a) × \(b) = \(product), \(product) ÷ \(a) = \(b)."
                    ))
                }

            case .class4:
                let maxA = tier == 1 ? 30 : (tier == 2 ? 55 : 85)
                let a = Int.random(in: 12...maxA)
                let b = Int.random(in: 3...(tier + 6))
                result.append(makeNumericQuestion(
                    grade: .class4,
                    prompt: "Calculate: \(a) × \(b) = ?",
                    visualCue: "📐",
                    answer: a * b,
                    range: 36...(maxA * 10),
                    explanation: "Multiply \(a) by \(b) to get \(a * b)."
                ))

            case .class5:
                let baseChoices = tier == 1 ? [20, 40, 60, 80, 100] : [50, 80, 120, 160, 200, 240]
                let pctChoices = tier == 1 ? [10, 25, 50] : [15, 20, 25, 50, 75]
                let base = baseChoices.randomElement() ?? 100
                let pct = pctChoices.randomElement() ?? 25
                let ans = (base * pct) / 100
                result.append(makeNumericQuestion(
                    grade: .class5,
                    prompt: "What is \(pct)% of \(base)?",
                    visualCue: "💯",
                    answer: ans,
                    range: 2...200,
                    explanation: "\(pct)% of \(base) is (\(pct) × \(base)) ÷ 100 = \(ans)."
                ))
            }
        }
        return result
    }

    private static func makeBeforeAfterQuestion(for grade: GradeLevel, tier: Int) -> QuizQuestion {
        let range: ClosedRange<Int>
        switch grade {
        case .kg:
            range = 2...(tier == 1 ? 10 : 20)
        case .class1:
            range = 10...(tier == 1 ? 40 : 95)
        case .class2:
            range = 50...(tier == 1 ? 150 : 500)
        case .class3:
            range = 100...999
        case .class4:
            range = 1000...5000
        case .class5:
            range = 10000...50000
        }

        let target = Int.random(in: range)
        let isAfter = Bool.random()
        let answer = isAfter ? target + 1 : target - 1
        let prompt = isAfter
            ? "What number comes right AFTER \(target)?"
            : "What number comes right BEFORE \(target)?"
        let visual = isAfter ? "\(target) ➡️ ❓" : "❓ ⬅️ \(target)"
        let explanation = isAfter
            ? "Adding 1 to \(target) gives the after number: \(answer)."
            : "Subtracting 1 from \(target) gives the before number: \(answer)."

        return makeNumericQuestion(
            grade: grade,
            prompt: prompt,
            visualCue: visual,
            answer: answer,
            range: max(0, range.lowerBound - 5)...(range.upperBound + 5),
            explanation: explanation
        )
    }

    private static func makeNumericQuestion(
        grade: GradeLevel,
        prompt: String,
        visualCue: String,
        answer: Int,
        range: ClosedRange<Int>,
        explanation: String
    ) -> QuizQuestion {
        var optionSet: Set<Int> = [answer]
        var attempts = 0
        while optionSet.count < 4 && attempts < 40 {
            attempts += 1
            let delta = Int.random(in: -6...6)
            let candidate = answer + delta
            if candidate >= range.lowerBound && candidate <= range.upperBound && candidate != answer {
                optionSet.insert(candidate)
            }
        }
        while optionSet.count < 4 {
            optionSet.insert(Int.random(in: range))
        }
        let shuffled = Array(optionSet).shuffled()
        let correctIndex = shuffled.firstIndex(of: answer) ?? 0
        return QuizQuestion(
            category: .maths,
            grade: grade,
            prompt: prompt,
            visualCue: visualCue,
            options: shuffled.map { "\($0)" },
            correctIndex: correctIndex,
            explanation: explanation
        )
    }

    // MARK: - Curated Maths

    private static func curatedMaths(for grade: GradeLevel) -> [QuizQuestion] {
        switch grade {
        case .kg:
            return [
                QuizQuestion(category: .maths, grade: .kg, prompt: "Which number comes right AFTER 5?", visualCue: "4️⃣ 5️⃣ ❓", options: ["4", "6", "7", "3"], correctIndex: 1, explanation: "Counting up: 4, 5, 6!"),
                QuizQuestion(category: .maths, grade: .kg, prompt: "Which number comes right BEFORE 8?", visualCue: "❓ 8️⃣ 9️⃣", options: ["6", "7", "9", "10"], correctIndex: 1, explanation: "Counting down from 8: 7 comes right before 8!"),
                QuizQuestion(category: .maths, grade: .kg, prompt: "Which shape has 3 sides?", visualCue: "🔺", options: ["Circle", "Square", "Triangle", "Star"], correctIndex: 2, explanation: "A triangle always has 3 sides and 3 corners.")
            ]
        case .class1:
            return [
                QuizQuestion(category: .maths, grade: .class1, prompt: "What number comes right BEFORE 30?", visualCue: "❓ ⬅️ 30", options: ["28", "29", "31", "20"], correctIndex: 1, explanation: "29 comes right before 30."),
                QuizQuestion(category: .maths, grade: .class1, prompt: "How many sides does a rectangle have?", visualCue: "▭", options: ["3", "4", "5", "6"], correctIndex: 1, explanation: "A rectangle has 4 sides and 4 corners."),
                QuizQuestion(category: .maths, grade: .class1, prompt: "What number is 1 ten and 4 ones?", visualCue: "🔟", options: ["41", "14", "15", "4"], correctIndex: 1, explanation: "1 ten (10) + 4 ones (4) = 14.")
            ]
        case .class2:
            return [
                QuizQuestion(category: .maths, grade: .class2, prompt: "What number comes right AFTER 199?", visualCue: "199 ➡️ ❓", options: ["198", "200", "201", "190"], correctIndex: 1, explanation: "199 + 1 = 200!"),
                QuizQuestion(category: .maths, grade: .class2, prompt: "How many minutes are in 1 hour?", visualCue: "⏰", options: ["30", "45", "60", "100"], correctIndex: 2, explanation: "1 full hour has 60 minutes.")
            ]
        case .class3:
            return [
                QuizQuestion(category: .maths, grade: .class3, prompt: "What fraction of a pizza is 1 slice out of 4 equal slices?", visualCue: "🍕", options: ["1/2", "1/3", "1/4", "4/1"], correctIndex: 2, explanation: "1 part out of 4 equal parts is written as 1/4."),
                QuizQuestion(category: .maths, grade: .class3, prompt: "What is the place value of 7 in 472?", visualCue: "💯", options: ["7", "70", "700", "2"], correctIndex: 1, explanation: "7 is in the tens place, so its value is 70.")
            ]
        case .class4:
            return [
                QuizQuestion(category: .maths, grade: .class4, prompt: "What is the perimeter of a square with side 6 cm?", visualCue: "📏", options: ["12 cm", "18 cm", "24 cm", "36 cm"], correctIndex: 2, explanation: "Perimeter of a square = 4 × side = 4 × 6 = 24 cm."),
                QuizQuestion(category: .maths, grade: .class4, prompt: "Which of these is a prime number?", visualCue: "🔍", options: ["9", "15", "17", "21"], correctIndex: 2, explanation: "17 has only two factors: 1 and 17.")
            ]
        case .class5:
            return [
                QuizQuestion(category: .maths, grade: .class5, prompt: "What is the area of a rectangle 8 cm long and 5 cm wide?", visualCue: "📐", options: ["13 sq cm", "26 sq cm", "40 sq cm", "80 sq cm"], correctIndex: 2, explanation: "Area = length × width = 8 × 5 = 40 sq cm."),
                QuizQuestion(category: .maths, grade: .class5, prompt: "Solve using order of operations: 4 + 3 × 2 = ?", visualCue: "🧮", options: ["14", "10", "11", "9"], correctIndex: 1, explanation: "Multiply first: 3 × 2 = 6, then add 4 to get 10.")
            ]
        }
    }

    // MARK: - Curated English (Includes Vowels, Spellings, and Object-to-Spelling Matching)

    private static func curatedEnglish(for grade: GradeLevel) -> [QuizQuestion] {
        switch grade {
        case .kg:
            return [
                QuizQuestion(category: .english, grade: .kg, prompt: "Pick the VOWEL from these letters:", visualCue: "🔤", options: ["K", "E", "T", "R"], correctIndex: 1, explanation: "The 5 vowels are A, E, I, O, U."),
                QuizQuestion(category: .english, grade: .kg, prompt: "Fill the missing vowel: 'C _ T'", visualCue: "🐱", options: ["A", "E", "O", "U"], correctIndex: 0, explanation: "C-A-T spells CAT!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Match the object to its correct spelling:", visualCue: "🍎", options: ["Apel", "Apple", "Aple", "Appl"], correctIndex: 1, explanation: "A-P-P-L-E spells Apple!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Match the object to its correct spelling:", visualCue: "🚌", options: ["Bus", "Bas", "Buss", "Buz"], correctIndex: 0, explanation: "B-U-S spells Bus!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Which word rhymes with 'CAT'?", visualCue: "🐱", options: ["Dog", "Hat", "Sun", "Cup"], correctIndex: 1, explanation: "Cat and Hat both end with the '-at' sound!")
            ]
        case .class1:
            return [
                QuizQuestion(category: .english, grade: .class1, prompt: "How many VOWELS are in the word 'BANANA'?", visualCue: "🍌", options: ["1", "2", "3", "4"], correctIndex: 2, explanation: "BANANA has three 'A's—all 3 are vowels!"),
                QuizQuestion(category: .english, grade: .class1, prompt: "Match the object to its correct spelling:", visualCue: "🐘", options: ["Eliphant", "Elephant", "Elefant", "Elephent"], correctIndex: 1, explanation: "E-L-E-P-H-A-N-T spells Elephant!"),
                QuizQuestion(category: .english, grade: .class1, prompt: "Which spelling is correct?", visualCue: "✏️", options: ["Frend", "Friend", "Freind", "Frind"], correctIndex: 1, explanation: "F-R-I-E-N-D spells Friend!"),
                QuizQuestion(category: .english, grade: .class1, prompt: "Fill the missing vowel: 'F _ S H'", visualCue: "🐟", options: ["A", "E", "I", "O"], correctIndex: 2, explanation: "F-I-S-H spells FISH!"),
                QuizQuestion(category: .english, grade: .class1, prompt: "Choose 'a' or 'an': '___ umbrella'", visualCue: "☂️", options: ["a", "an", "two", "many"], correctIndex: 1, explanation: "Use 'an' before words starting with a vowel sound (u).")
            ]
        case .class2:
            return [
                QuizQuestion(category: .english, grade: .class2, prompt: "Match the object to its correct spelling:", visualCue: "🦋", options: ["Buterfly", "Butterfly", "Butterfli", "Buterflye"], correctIndex: 1, explanation: "B-U-T-T-E-R-F-L-Y spells Butterfly!"),
                QuizQuestion(category: .english, grade: .class2, prompt: "Which word contains ALL 5 vowels (a, e, i, o, u)?", visualCue: "🔤", options: ["Education", "Mountain", "Rainbow", "School"], correctIndex: 0, explanation: "E-d-u-c-a-t-i-o-n has e, u, a, i, and o!"),
                QuizQuestion(category: .english, grade: .class2, prompt: "Pick the correctly spelled word:", visualCue: "🌈", options: ["Rainbo", "Rainbow", "Ranbow", "Raynbow"], correctIndex: 1, explanation: "R-A-I-N-B-O-W spells Rainbow!"),
                QuizQuestion(category: .english, grade: .class2, prompt: "Which word is a NOUN (a naming word)?", visualCue: "🏷️", options: ["Jump", "Happy", "School", "Quickly"], correctIndex: 2, explanation: "School is a place, so it is a noun."),
                QuizQuestion(category: .english, grade: .class2, prompt: "What is the past tense of 'GO'?", visualCue: "⏳", options: ["Goed", "Going", "Went", "Gone"], correctIndex: 2, explanation: "'Went' is the past tense of 'go'.")
            ]
        case .class3:
            return [
                QuizQuestion(category: .english, grade: .class3, prompt: "Match the object to its correct spelling:", visualCue: "🚲", options: ["Bicicle", "Bicycle", "Bycicle", "Bicycel"], correctIndex: 1, explanation: "B-I-C-Y-C-L-E spells Bicycle!"),
                QuizQuestion(category: .english, grade: .class3, prompt: "Which word has two consecutive vowels ('ea')?", visualCue: "📖", options: ["Bread", "Table", "Clock", "Brush"], correctIndex: 0, explanation: "B-r-e-a-d has the vowels 'e' and 'a' together."),
                QuizQuestion(category: .english, grade: .class3, prompt: "Pick the correctly spelled word:", visualCue: "🦁", options: ["Beautifull", "Beautiful", "Beutiful", "Beatiful"], correctIndex: 1, explanation: "B-E-A-U-T-I-F-U-L spells Beautiful!"),
                QuizQuestion(category: .english, grade: .class3, prompt: "Choose a synonym (similar word) for 'HAPPY':", visualCue: "😊", options: ["Angry", "Joyful", "Tired", "Slow"], correctIndex: 1, explanation: "Joyful means the same as happy.")
            ]
        case .class4:
            return [
                QuizQuestion(category: .english, grade: .class4, prompt: "Match the object to its correct spelling:", visualCue: "🔭", options: ["Teleskope", "Telescope", "Telascope", "Telescop"], correctIndex: 1, explanation: "T-E-L-E-S-C-O-P-E spells Telescope!"),
                QuizQuestion(category: .english, grade: .class4, prompt: "Choose the correct spelling:", visualCue: "📅", options: ["Calender", "Calendar", "Calandar", "Callendar"], correctIndex: 1, explanation: "C-A-L-E-N-D-A-R ends with '-ar'."),
                QuizQuestion(category: .english, grade: .class4, prompt: "What does the prefix 'UN-' mean in 'unhappy'?", visualCue: "🔤", options: ["Very", "Again", "Not", "Before"], correctIndex: 2, explanation: "'Un-' means 'not', so unhappy means not happy."),
                QuizQuestion(category: .english, grade: .class4, prompt: "What does the idiom 'piece of cake' mean?", visualCue: "🍰", options: ["Very tasty", "Very easy", "Very expensive", "Very small"], correctIndex: 1, explanation: "'Piece of cake' means something is very easy to do.")
            ]
        case .class5:
            return [
                QuizQuestion(category: .english, grade: .class5, prompt: "Match the object to its correct spelling:", visualCue: "🧭", options: ["Compas", "Compass", "Cumpass", "Compess"], correctIndex: 1, explanation: "C-O-M-P-A-S-S has a double 's' at the end."),
                QuizQuestion(category: .english, grade: .class5, prompt: "Pick the correctly spelled word:", visualCue: "🏫", options: ["Enviroment", "Environment", "Environmant", "Enviranment"], correctIndex: 1, explanation: "E-N-V-I-R-O-N-M-E-N-T includes the silent 'n' before 'ment'."),
                QuizQuestion(category: .english, grade: .class5, prompt: "Which word is an ANTONYM of 'GENEROUS'?", visualCue: "🎁", options: ["Kind", "Selfish", "Helpful", "Wealthy"], correctIndex: 1, explanation: "Selfish is the opposite of generous."),
                QuizQuestion(category: .english, grade: .class5, prompt: "Which sentence uses a simile?", visualCue: "✨", options: ["The wind howled.", "He is as fast as a cheetah.", "Time is a thief.", "Rain fell all day."], correctIndex: 1, explanation: "A simile compares two things using 'as' or 'like'.")
            ]
        }
    }

    // MARK: - Curated EVS

    private static func curatedEVS(for grade: GradeLevel) -> [QuizQuestion] {
        switch grade {
        case .kg:
            return [
                QuizQuestion(category: .evs, grade: .kg, prompt: "Which animal says 'Moo'?", visualCue: "🐄", options: ["Dog", "Cow", "Cat", "Duck"], correctIndex: 1, explanation: "A cow says Moo!"),
                QuizQuestion(category: .evs, grade: .kg, prompt: "Which fruit is yellow and monkeys love it?", visualCue: "🐒", options: ["Apple", "Banana", "Grape", "Watermelon"], correctIndex: 1, explanation: "Monkeys love yellow bananas!"),
                QuizQuestion(category: .evs, grade: .kg, prompt: "What do we use to see the world around us?", visualCue: "👀", options: ["Ears", "Nose", "Eyes", "Hands"], correctIndex: 2, explanation: "We see with our eyes!"),
                QuizQuestion(category: .evs, grade: .kg, prompt: "What color is the sky on a sunny day?", visualCue: "🌤️", options: ["Green", "Blue", "Purple", "Orange"], correctIndex: 1, explanation: "The daytime sky looks bright blue!")
            ]
        case .class1:
            return [
                QuizQuestion(category: .evs, grade: .class1, prompt: "Which part of a plant grows under the soil?", visualCue: "🌱", options: ["Leaf", "Flower", "Root", "Fruit"], correctIndex: 2, explanation: "Roots grow underground and absorb water."),
                QuizQuestion(category: .evs, grade: .class1, prompt: "Who helps us when we are sick?", visualCue: "🩺", options: ["Pilot", "Doctor", "Chef", "Painter"], correctIndex: 1, explanation: "Doctors care for us and help us get healthy."),
                QuizQuestion(category: .evs, grade: .class1, prompt: "Which is a healthy breakfast food?", visualCue: "🥣", options: ["Candy", "Oats & Fruit", "Soda", "Chips"], correctIndex: 1, explanation: "Oats and fruit give us energy to learn and play!"),
                QuizQuestion(category: .evs, grade: .class1, prompt: "How many sense organs do humans have?", visualCue: "👂", options: ["3", "4", "5", "6"], correctIndex: 2, explanation: "We have 5 senses: sight, hearing, smell, taste, and touch.")
            ]
        case .class2:
            return [
                QuizQuestion(category: .evs, grade: .class2, prompt: "What gas do plants release that humans need to breathe?", visualCue: "🌳", options: ["Nitrogen", "Oxygen", "Helium", "Smoke"], correctIndex: 1, explanation: "Plants release oxygen, which keeps us alive!"),
                QuizQuestion(category: .evs, grade: .class2, prompt: "Where does rainwater mostly come from?", visualCue: "🌧️", options: ["Clouds", "Caves", "Trees", "Roads"], correctIndex: 0, explanation: "Water evaporates, forms clouds, and falls back as rain."),
                QuizQuestion(category: .evs, grade: .class2, prompt: "Which animal lives both on land and in water?", visualCue: "🐸", options: ["Lion", "Frog", "Eagle", "Camel"], correctIndex: 1, explanation: "Frogs are amphibians and live on land and in water."),
                QuizQuestion(category: .evs, grade: .class2, prompt: "Which season is the warmest of the year?", visualCue: "☀️", options: ["Winter", "Summer", "Monsoon", "Autumn"], correctIndex: 1, explanation: "Summer is the hottest season.")
            ]
        case .class3:
            return [
                QuizQuestion(category: .evs, grade: .class3, prompt: "Which planet is known as the 'Red Planet'?", visualCue: "🪐", options: ["Venus", "Mars", "Jupiter", "Saturn"], correctIndex: 1, explanation: "Mars looks red because of iron oxide (rust) on its surface."),
                QuizQuestion(category: .evs, grade: .class3, prompt: "What are the three states of matter?", visualCue: "🧊", options: ["Hot, Cold, Warm", "Solid, Liquid, Gas", "Rock, Sand, Soil", "Big, Medium, Small"], correctIndex: 1, explanation: "Matter exists as Solid, Liquid, and Gas."),
                QuizQuestion(category: .evs, grade: .class3, prompt: "Which is the largest organ on the outside of our body?", visualCue: "🧬", options: ["Heart", "Skin", "Brain", "Lungs"], correctIndex: 1, explanation: "Skin covers our whole body and is our largest organ."),
                QuizQuestion(category: .evs, grade: .class3, prompt: "What is the main source of energy for Earth?", visualCue: "🌞", options: ["The Moon", "The Sun", "Wind", "Oceans"], correctIndex: 1, explanation: "The Sun provides light and heat energy to all life on Earth.")
            ]
        case .class4:
            return [
                QuizQuestion(category: .evs, grade: .class4, prompt: "Which organ pumps blood throughout the human body?", visualCue: "❤️", options: ["Lungs", "Stomach", "Heart", "Liver"], correctIndex: 2, explanation: "The heart pumps blood to every part of the body."),
                QuizQuestion(category: .evs, grade: .class4, prompt: "What process do plants use to make their own food?", visualCue: "🌿", options: ["Digestion", "Photosynthesis", "Evaporation", "Respiration"], correctIndex: 1, explanation: "Plants use sunlight, water, and carbon dioxide in photosynthesis."),
                QuizQuestion(category: .evs, grade: .class4, prompt: "Which of these is a renewable energy source?", visualCue: "🌬️", options: ["Coal", "Solar Power", "Petrol", "Diesel"], correctIndex: 1, explanation: "Solar energy comes from sunlight and never runs out."),
                QuizQuestion(category: .evs, grade: .class4, prompt: "In a food chain, animals that eat ONLY plants are called:", visualCue: "🦌", options: ["Carnivores", "Herbivores", "Omnivores", "Decomposers"], correctIndex: 1, explanation: "Herbivores eat only plants.")
            ]
        case .class5:
            return [
                QuizQuestion(category: .evs, grade: .class5, prompt: "Which layer of Earth's atmosphere protects us from UV rays?", visualCue: "🛡️", options: ["Ozone Layer", "Crust", "Core", "Troposphere"], correctIndex: 0, explanation: "The ozone layer absorbs harmful ultraviolet rays from the Sun."),
                QuizQuestion(category: .evs, grade: .class5, prompt: "Which vitamin do we mainly get from morning sunlight?", visualCue: "☀️", options: ["Vitamin A", "Vitamin C", "Vitamin D", "Vitamin K"], correctIndex: 2, explanation: "Sunlight helps our skin produce Vitamin D for strong bones."),
                QuizQuestion(category: .evs, grade: .class5, prompt: "What is the hardest natural substance on Earth?", visualCue: "💎", options: ["Gold", "Iron", "Diamond", "Quartz"], correctIndex: 2, explanation: "Diamond is the hardest naturally occurring mineral."),
                QuizQuestion(category: .evs, grade: .class5, prompt: "Which gas makes up about 78% of Earth's air?", visualCue: "💨", options: ["Oxygen", "Nitrogen", "Carbon Dioxide", "Argon"], correctIndex: 1, explanation: "Earth's atmosphere is about 78% nitrogen and 21% oxygen.")
            ]
        }
    }
}
