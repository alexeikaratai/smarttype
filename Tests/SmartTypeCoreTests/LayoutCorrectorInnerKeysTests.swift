import Testing

@testable import SmartTypeCore

/// Mixed text is read word by word, and a key between two letters of a word says which side is
/// a word: a letter the other layout types as punctuation makes the reading none, punctuation it
/// types as a letter makes the word as typed none. Keys at the ends say nothing.
@Suite struct LayoutCorrectorInnerKeysTests {
    private let russianWin = KeyboardLayout.russianPC.id
    private let us = KeyboardLayout.usQwerty.id

    /// macOS's English dictionary takes single letters, "cv", "kk", "yr" and "hl" (measured).
    private let fixer = LayoutCorrector(
        layouts: BuiltInLayouts().layouts,
        detector: LanguageDetector(scorers: [
            PhonotacticScorer(),
            FakeLexicon(known: [
                .english: ["b", "cv", "kk", "yr", "hl", "it", "hello"],
                .russian: ["привет", "люблю", "шею"],
            ]),
        ]))

    /// «эбби» read as `",,b` scored as "b", and the name was replaced.
    @Test(arguments: ["эбби", "сэм", "хэнк", "брэд"])
    func aNameWhoseLettersTheOtherLayoutTypesAsPunctuationStays(_ name: String) {
        #expect(fixer.correct("\(name) ghbdtn") == Correction(text: "\(name) привет", targetLayoutID: russianWin))
    }

    /// `k.,k.` read as "kk", which the dictionary knows, and «люблю» was never tried.
    @Test func punctuationTheOtherLayoutTypesAsLettersIsNoEnglishWord() {
        #expect(fixer.correct("привет k.,k.") == Correction(text: "привет люблю", targetLayoutID: russianWin))
    }

    /// A full stop is "ю" in Russian – PC, and «шею» is a word: at the end of "it." it is
    /// punctuation all the same (measured: such a reading is a Russian word for 3.4% of English
    /// words with a full stop).
    @Test func punctuationAtTheEndOfAWordKeepsItAWord() {
        #expect(fixer.correct("привет it.") == nil)
    }

    /// «ю» at the end of «Руддщю» is a full stop in U.S., not a letter lost inside a word.
    @Test func aLetterAtTheEndMayBecomePunctuation() {
        #expect(fixer.correct("Руддщю ghbdtn") == Correction(text: "Hello. привет", targetLayoutID: russianWin))
    }

    /// A hyphen is a hyphen in both layouts.
    @Test func aHyphenBetweenLettersStaysAWord() {
        #expect(fixer.correct("привет rnj-nj") == Correction(text: "привет кто-то", targetLayoutID: russianWin))
    }

    /// A selection one layout typed whole is converted whole: the person asked for exactly that.
    @Test func aSelectionTypedInOneLayoutIsStillConvertedWhole() {
        #expect(fixer.correct("сэм") == Correction(text: "c'v", targetLayoutID: us))
    }
}
