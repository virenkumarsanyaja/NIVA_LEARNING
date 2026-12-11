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
            let generated = generateMathsQuestions(for: grade, tier: tier, count: max(count, 6))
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

    // MARK: - Dynamic Maths Generator (Scales with Grade + Complexity Tier)

    private static func generateMathsQuestions(for grade: GradeLevel, tier: Int, count: Int) -> [QuizQuestion] {
        var result: [QuizQuestion] = []
        let emojis = ["🍎", "⭐️", "🦋", "🎈", "🍓", "🐥"]

        for _ in 0..<count {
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
                QuizQuestion(category: .maths, grade: .kg, prompt: "Which number comes right after 5?", visualCue: "1️⃣ 2️⃣ 3️⃣ 4️⃣ 5️⃣ ❓", options: ["4", "6", "7", "3"], correctIndex: 1, explanation: "Counting up: 4, 5, 6!"),
                QuizQuestion(category: .maths, grade: .kg, prompt: "Which shape has 3 sides?", visualCue: "🔺", options: ["Circle", "Square", "Triangle", "Star"], correctIndex: 2, explanation: "A triangle always has 3 sides and 3 corners."),
                QuizQuestion(category: .maths, grade: .kg, prompt: "Which number is the BIGGEST?", visualCue: "🎈", options: ["2", "9", "4", "6"], correctIndex: 1, explanation: "9 is greater than 2, 4, and 6.")
            ]
        case .class1:
            return [
                QuizQuestion(category: .maths, grade: .class1, prompt: "How many sides does a rectangle have?", visualCue: "▭", options: ["3", "4", "5", "6"], correctIndex: 1, explanation: "A rectangle has 4 sides and 4 corners."),
                QuizQuestion(category: .maths, grade: .class1, prompt: "What number is 1 ten and 4 ones?", visualCue: "🔟", options: ["41", "14", "15", "4"], correctIndex: 1, explanation: "1 ten (10) + 4 ones (4) = 14.")
            ]
        case .class2:
            return [
                QuizQuestion(category: .maths, grade: .class2, prompt: "How many minutes are in 1 hour?", visualCue: "⏰", options: ["30", "45", "60", "100"], correctIndex: 2, explanation: "1 full hour has 60 minutes."),
                QuizQuestion(category: .maths, grade: .class2, prompt: "Which number is an EVEN number?", visualCue: "🔢", options: ["13", "27", "34", "41"], correctIndex: 2, explanation: "34 ends in 4, so it can be divided equally by 2.")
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

    // MARK: - Curated English

    private static func curatedEnglish(for grade: GradeLevel) -> [QuizQuestion] {
        switch grade {
        case .kg:
            return [
                QuizQuestion(category: .english, grade: .kg, prompt: "Which letter does 'Apple' start with?", visualCue: "🍎", options: ["A", "B", "C", "D"], correctIndex: 0, explanation: "A is for Apple!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Which word rhymes with 'CAT'?", visualCue: "🐱", options: ["Dog", "Hat", "Sun", "Cup"], correctIndex: 1, explanation: "Cat and Hat both end with the '-at' sound!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Which letter makes the 'Buh' sound for Ball?", visualCue: "⚽", options: ["P", "M", "B", "T"], correctIndex: 2, explanation: "B is for Ball!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Which word rhymes with 'SUN'?", visualCue: "☀️", options: ["Fun", "Tree", "Ball", "Fish"], correctIndex: 0, explanation: "Sun and Fun rhyme together!"),
                QuizQuestion(category: .english, grade: .kg, prompt: "Pick the vowel from these letters:", visualCue: "🔤", options: ["K", "E", "T", "R"], correctIndex: 1, explanation: "The vowels are A, E, I, O, U.")
            ]
        case .class1:
            return [
                QuizQuestion(category: .english, grade: .class1, prompt: "What is the plural of 'Book'?", visualCue: "📖", options: ["Bookes", "Books", "Bookies", "Book"], correctIndex: 1, explanation: "Add -s to make more than one book: Books."),
                QuizQuestion(category: .english, grade: .class1, prompt: "Choose the correct word: 'The dog ___ fast.'", visualCue: "🐶", options: ["run", "runs", "running", "blue"], correctIndex: 1, explanation: "For one dog, we say 'The dog runs fast.'"),
                QuizQuestion(category: .english, grade: .class1, prompt: "What is the opposite of 'HOT'?", visualCue: "🔥", options: ["Warm", "Cold", "Bright", "Tall"], correctIndex: 1, explanation: "Cold is the opposite of hot."),
                QuizQuestion(category: .english, grade: .class1, prompt: "Which word is spelled correctly?", visualCue: "✏️", options: ["Frend", "Friend", "Freind", "Frind"], correctIndex: 1, explanation: "F-R-I-E-N-D spells Friend!"),
                QuizQuestion(category: .english, grade: .class1, prompt: "Choose 'a' or 'an': '___ elephant'", visualCue: "🐘", options: ["a", "an", "the two", "many"], correctIndex: 1, explanation: "Use 'an' before words starting with a vowel sound.")
            ]
        case .class2:
            return [
                QuizQuestion(category: .english, grade: .class2, prompt: "Which word is a NOUN (a naming word)?", visualCue: "🏷️", options: ["Jump", "Happy", "School", "Quickly"], correctIndex: 2, explanation: "School is a place, so it is a noun."),
                QuizQuestion(category: .english, grade: .class2, prompt: "Which word is a VERB (an action word)?", visualCue: "🏃", options: ["Table", "Dance", "Yellow", "Soft"], correctIndex: 1, explanation: "Dance shows an action, so it is a verb."),
                QuizQuestion(category: .english, grade: .class2, prompt: "What is the opposite of 'BRAVE'?", visualCue: "🦁", options: ["Strong", "Timid", "Loud", "Kind"], correctIndex: 1, explanation: "Timid (shy or fearful) is the opposite of brave."),
                QuizQuestion(category: .english, grade: .class2, prompt: "What is the past tense of 'GO'?", visualCue: "⏳", options: ["Goed", "Going", "Went", "Gone"], correctIndex: 2, explanation: "'Went' is the past tense of 'go'."),
                QuizQuestion(category: .english, grade: .class2, prompt: "Which punctuation ends a question?", visualCue: "❓", options: [".", "!", "?", ","], correctIndex: 2, explanation: "A question always ends with a question mark (?).")
            ]
        case .class3:
            return [
                QuizQuestion(category: .english, grade: .class3, prompt: "Which word is an ADJECTIVE in 'The fluffy cat slept'?", visualCue: "🐈", options: ["The", "Fluffy", "Cat", "Slept"], correctIndex: 1, explanation: "'Fluffy' describes the cat, making it an adjective."),
                QuizQuestion(category: .english, grade: .class3, prompt: "Choose a synonym (similar word) for 'HAPPY':", visualCue: "😊", options: ["Angry", "Joyful", "Tired", "Slow"], correctIndex: 1, explanation: "Joyful means the same as happy."),
                QuizQuestion(category: .english, grade: .class3, prompt: "Which word is a PRONOUN?", visualCue: "👤", options: ["They", "Mountain", "Sing", "Green"], correctIndex: 0, explanation: "'They' replaces a noun, so it is a pronoun."),
                QuizQuestion(category: .english, grade: .class3, prompt: "Pick the correctly punctuated sentence:", visualCue: "✍️", options: ["where are you going.", "Where are you going?", "where are you going?", "Where are you going!"], correctIndex: 1, explanation: "Sentences start with a capital letter and questions end with '?'.")
            ]
        case .class4:
            return [
                QuizQuestion(category: .english, grade: .class4, prompt: "What does the prefix 'UN-' mean in 'unhappy'?", visualCue: "🔤", options: ["Very", "Again", "Not", "Before"], correctIndex: 2, explanation: "'Un-' means 'not', so unhappy means not happy."),
                QuizQuestion(category: .english, grade: .class4, prompt: "Identify the adverb: 'She spoke softly to the puppy.'", visualCue: "🗣️", options: ["She", "Spoke", "Softly", "Puppy"], correctIndex: 2, explanation: "'Softly' tells us how she spoke, so it is an adverb."),
                QuizQuestion(category: .english, grade: .class4, prompt: "What does the idiom 'piece of cake' mean?", visualCue: "🍰", options: ["Very tasty", "Very easy", "Very expensive", "Very small"], correctIndex: 1, explanation: "'Piece of cake' means something is very easy to do."),
                QuizQuestion(category: .english, grade: .class4, prompt: "Choose the correct homophone: 'I can ___ the birds singing.'", visualCue: "🐦", options: ["here", "hear", "hair", "hare"], correctIndex: 1, explanation: "'Hear' is what you do with your ears.")
            ]
        case .class5:
            return [
                QuizQuestion(category: .english, grade: .class5, prompt: "Which word is an ANTONYM of 'GENEROUS'?", visualCue: "🎁", options: ["Kind", "Selfish", "Helpful", "Wealthy"], correctIndex: 1, explanation: "Selfish is the opposite of generous."),
                QuizQuestion(category: .english, grade: .class5, prompt: "Complete the analogy: 'Book is to Read as Song is to ___'", visualCue: "🎵", options: ["Write", "Listen", "Dance", "Paper"], correctIndex: 1, explanation: "You read a book and listen to a song."),
                QuizQuestion(category: .english, grade: .class5, prompt: "Which sentence uses a simile?", visualCue: "✨", options: ["The wind howled.", "He is as fast as a cheetah.", "Time is a thief.", "Rain fell all day."], correctIndex: 1, explanation: "A simile compares two things using 'as' or 'like'."),
                QuizQuestion(category: .english, grade: .class5, prompt: "What does 'Benevolent' mean?", visualCue: "💛", options: ["Kind and caring", "Loud and noisy", "Dark and gloomy", "Quick and sharp"], correctIndex: 0, explanation: "Benevolent means well-meaning and kindly.")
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
