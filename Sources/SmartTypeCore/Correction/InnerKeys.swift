/// Which side of a conversion is a word, judged by the keys strictly between a word's first and
/// last letter. A letter the other layout types as punctuation makes the reading no word:
/// «эбби» reads as `",,b`, whose letters alone, "b", macOS's English dictionary knows, since it
/// knows single letters, "cv" and "kk" (measured). Punctuation the other layout types as a letter
/// makes the word as typed no word: `k.,k.` is «люблю», not the "kk" its letters spell. The ends
/// say nothing: a full stop after "it" is "ю" in Russian – PC, and «шею» is a word, as such a
/// reading is for 3.4% of English words with a full stop (measured on OpenSubtitles frequencies).
struct InnerKeys {
    /// No letter inside the word becomes punctuation.
    let keepLetters: Bool
    /// No punctuation inside the word becomes a letter.
    let keepPunctuation: Bool

    init(of word: String, through converter: LayoutConverter) {
        let characters = Array(word)
        guard let first = characters.firstIndex(where: \.isLetter),
            let last = characters.lastIndex(where: \.isLetter), first < last
        else {
            keepLetters = true
            keepPunctuation = true
            return
        }
        let inside = characters[(first + 1)..<last].map {
            (isLetter: $0.isLetter, typed: converter.convert(String($0)))
        }
        keepLetters = inside.allSatisfy { !$0.isLetter || $0.typed.allSatisfy(\.isLetter) }
        keepPunctuation = inside.allSatisfy { $0.isLetter || !$0.typed.contains(where: \.isLetter) }
    }
}
