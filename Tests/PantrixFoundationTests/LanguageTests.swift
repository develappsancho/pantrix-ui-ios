import Foundation
import SwiftUI
import Testing

@testable import PantrixFoundation

struct LanguageTests {
    private nonisolated static let packs = ["English": PantrixStrings.english, "Turkish": .turkish, "Arabic": .arabic]

    /// The words this library has no use for (`Parity/known-differences.txt`).
    private nonisolated static let left: Set = ["dropFilesHere", "orChooseFiles", "saveFile"]

    /// The words that library leaves to the platform's own screen reader, and what they are in each language.
    private nonisolated static let added: [String: [String: String]] = [
        "expand": ["English": "Expand", "Turkish": "Genişlet", "Arabic": "توسيع"],
        "collapse": ["English": "Collapse", "Turkish": "Daralt", "Arabic": "طي"]
    ]

    @Test(arguments: packs.keys.sorted())
    func `the words are the Compose Multiplatform library's`(_ language: String) throws {
        let pinned = try Pinned.words()
        let english = try #require(pinned["English"])
        let own = try #require(pinned[language])
        let pack = try #require(Self.packs[language])
        var written: [String: Pinned.Word] = [:]
        for child in Mirror(reflecting: pack.words).children {
            guard let name = child.label else { continue }
            if let text = child.value as? String { written[name] = .one(text) }
            if let list = child.value as? [String] { written[name] = .many(list) }
        }
        #expect(Set(written.keys) == Set(english.keys).subtracting(Self.left).union(Self.added.keys))
        for (name, words) in Self.added {
            #expect(written.removeValue(forKey: name) == words[language].map(Pinned.Word.one))
        }
        for (name, word) in written {
            #expect(word == own[name] ?? english[name], "\(name)")
        }
    }

    @Test func `a pack is changed word by word`() {
        let own = PantrixStrings.english.copy {
            $0.close = "Dismiss"
            $0.monthNames = (1...12).map { "M\($0)" }
            $0.dateTemplate = "{year}/{month}/{day}"
        }
        #expect(own.close == "Dismiss")
        #expect(own.date(day: 13, month: 10, year: 2026) == "2026/M10/13")
        #expect(own.search == PantrixStrings.english.search)
        #expect(own != .english)
        #expect(PantrixStrings.english.copy { _ in } == .english)
        #expect(own.words.copy == "Copy", "a word whose name a function has")
    }

    @Test func `a language has its own pack and any other the English one`() {
        #expect(PantrixStrings.forLocale(PantrixLocale("tr-TR")) == .turkish)
        #expect(PantrixStrings.forLocale(PantrixLocale("ar-EG")) == .arabic)
        #expect(PantrixStrings.forLocale(PantrixLocale("de")) == .english)
    }

    @Test func `a sentence takes what it is given in each language`() {
        let packs: [PantrixStrings] = [.english, .turkish, .arabic]
        func said(_ sentence: (PantrixStrings) -> String) -> [String] { packs.map(sentence) }
        #expect(
            said { $0.characterCount(12, max: 40) } == [
                "Characters entered: 12 of 40", "Girilen karakter sayısı: 12, en fazla 40",
                "الأحرف المُدخلة: ١٢ من ٤٠"
            ]
        )
        #expect(said { $0.remove("Kotlin") } == ["Remove Kotlin", "Kotlin öğesini kaldır", "إزالة Kotlin"])
        #expect(said { $0.slidePosition(2, count: 5) }.prefix(2) == ["Slide 2 of 5", "Slayt 2 / 5"])
        #expect(said { $0.itemCount(3) } == ["Items: 3", "Öğe sayısı: 3", "عدد العناصر: ٣"])
        #expect(
            said { $0.jsonUnreadable(line: 3, column: 14) }.prefix(2) == [
                "JSON could not be read: line 3, column 14", "JSON okunamadı: satır 3, sütun 14"
            ]
        )
        #expect(said { $0.level(2) } == ["Level 2", "Düzey 2", "المستوى ٢"])
        #expect(said { $0.pageOf(3, count: 10) } == ["Page 3 of 10", "Sayfa 3 / 10", "الصفحة ٣ من ١٠"])
        #expect(said { $0.selectRow(nil) }.prefix(2) == ["Select row", "Satırı seç"])
        #expect(said { $0.selectRow("Ada") } == ["Select Ada", "Ada satırını seç", "تحديد Ada"])
        #expect(said { $0.rowDetails("Ada") } == ["Details of Ada", "Ada ayrıntıları", "تفاصيل Ada"])
        #expect(said { $0.rowRange(11, 20, count: 48) } == ["11–20 of 48", "11–20 / 48", "١١–٢٠ من ٤٨"])
        #expect(said { $0.flowFrom("Visits") } == ["From Visits", "Kaynak: Visits", "من Visits"])
        #expect(said { $0.shareOfFirst("41.3%") }.first == "41.3% of the first")
        #expect(said { $0.more(3) } == ["+3 more", "+3 daha", "+٣ أخرى"])
        #expect(said { $0.itemPosition(2, count: 4) } == ["2 of 4", "4 öğeden 2.", "٢ من ٤"])
        #expect(said { $0.matchPosition(3, count: 41) } == ["3 of 41", "3 / 41", "٣ من ٤١"])
        #expect(
            said { $0.diffSummary(added: 12, removed: 4) } == [
                "Added: 12, removed: 4", "Eklenen: 12, çıkan: 4", "المضاف: ١٢، المحذوف: ٤"
            ]
        )
        #expect(PantrixStrings.english.selectRow("{count}").contains("{count}"), "a name is written as it is")
    }

    @Test func `every sentence takes its parts in every language and leaves no mark behind`() {
        for pack in [PantrixStrings.english, .turkish, .arabic] {
            let named = [
                pack.codeEditorKeys("N"), pack.columnWidth("N"), pack.dateFormat("N"), pack.dateFrom("N"),
                pack.dateUntil("N"), pack.flowFrom("N"), pack.flowTo("N"), pack.remove("N"), pack.rowDetails("N"),
                pack.selectRow("N"), pack.shareOfFirst("N"), pack.shareOfPrevious("N"), pack.timeFormat("N"),
                pack.timeFrom("N"), pack.timeUntil("N"), pack.dateBetween("N", "Z"), pack.timeBetween("N", "Z"),
                pack.range("N", "Z")
            ]
            for sentence in named { #expect(sentence.contains("N") && !sentence.contains("{"), "\(sentence)") }
            for sentence in named.suffix(3) { #expect(sentence.contains("Z"), "\(sentence)") }
            #expect(pack.named("Mar", "237") == "Mar: 237")
            #expect(pack.valueRange("200", "300") == "200 – 300")
            let seven = pack.number(7)
            let counted = [
                pack.diffAdded(7), pack.diffRemoved(7), pack.diffUnchangedLines(7), pack.filesAdded(7),
                pack.filesRejected(7), pack.findingCount(7), pack.itemCount(7), pack.level(7), pack.matchCount(7),
                pack.more(7), pack.overLimit(7), pack.page(7), pack.selectedCount(7), pack.sortOrder(7)
            ]
            for sentence in counted { #expect(sentence.contains(seven) && !sentence.contains("{"), "\(sentence)") }
            #expect(Set(named + counted).count == named.count + counted.count, "each says something of its own")
            #expect(pack.longMonthYear(month: 10, year: 2026).contains(pack.number(2026)))
        }
    }

    @Test func `a date is written in the order of its language`() {
        let packs: [PantrixStrings] = [.english, .turkish, .arabic]
        #expect(
            packs.map { $0.date(day: 13, month: 10, year: 2026) } == ["Oct 13, 2026", "13 Eki 2026", "١٣ أكتوبر ٢٠٢٦"]
        )
        #expect(packs.map { $0.dayMonth(day: 13, month: 10) } == ["Oct 13", "13 Eki", "١٣ أكتوبر"])
        #expect(packs.map { $0.monthYear(month: 10, year: 2026) } == ["Oct 2026", "Eki 2026", "أكتوبر ٢٠٢٦"])
        #expect(
            packs.map { $0.longDate(day: 17, month: 10, year: 2026) } == [
                "Saturday, October 17, 2026", "17 Ekim 2026 Cumartesi", "السبت، ١٧ أكتوبر ٢٠٢٦"
            ]
        )
        #expect(
            packs.map { $0.fullDate(day: 28, month: 10, year: 2026) } == [
                "October 28, 2026", "28 Ekim 2026", "٢٨ أكتوبر ٢٠٢٦"
            ]
        )
        #expect([0, 1, 12, 13].map(PantrixStrings.english.month) == ["Jan", "Jan", "Dec", "Dec"])
        #expect([0, 1, 7, 8].map(PantrixStrings.english.weekday) == ["Sunday", "Monday", "Sunday", "Monday"])
        #expect((1...7).map(PantrixStrings.turkish.shortWeekday) == ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"])
    }

    @Test func `a time is written by the clock the caller asks for`() {
        let packs: [PantrixStrings] = [.english, .turkish, .arabic]
        #expect(packs.map { $0.time(hour: 14, minute: 5, is24Hour: false) } == ["2:05 PM", "ÖS 2:05", "٢:٠٥ م"])
        #expect(packs.map { $0.time(hour: 14, minute: 5, is24Hour: true) } == ["14:05", "14:05", "١٤:٠٥"])
        let twelve = [0, 12, 13, 24, -1].map { PantrixStrings.english.time(hour: $0, minute: 0, is24Hour: false) }
        #expect(twelve == ["12:00 AM", "12:00 PM", "1:00 PM", "12:00 AM", "11:00 PM"])
        #expect(PantrixStrings.english.time(hour: 9, minute: 5, second: 7, is24Hour: false) == "9:05:07 AM")
        #expect(PantrixStrings.arabic.clock(hour: 9, minute: 5) == "٠٩:٠٥")
    }

    @Test func `a file's size is written by the thousand`() {
        let sizes = [0, 999, 1000, 1234, 9940, 9960, 12_345, 999_499, 999_500, 34_000_000, 1_500_000_000]
        let written = [
            "0 B", "999 B", "1 KB", "1.2 KB", "9.9 KB", "10 KB", "12 KB", "999 KB", "1 MB", "34 MB", "1.5 GB"
        ]
        #expect(sizes.map(PantrixStrings.english.fileSize) == written)
        #expect(PantrixStrings.english.fileSize(2_000_000_000_000) == "2,000 GB")
        #expect([512, 1234].map(PantrixStrings.turkish.fileSize) == ["512 bayt", "1,2 KB"])
    }

    @Test func `names are joined as each language joins them`() {
        let packs: [PantrixStrings] = [.english, .turkish, .arabic]
        #expect(packs.map { $0.list([]) } == ["", "", ""])
        #expect(packs.map { $0.list(["a", "b"]) } == ["a and b", "a ve b", "a وb"])
        #expect(packs.map { $0.list(["a", "b", "c"]) } == ["a, b, and c", "a, b ve c", "a، b، وc"])
        #expect(packs.map { $0.list(["a", "b"], conjunction: .or) } == ["a or b", "a veya b", "a أو b"])
        #expect(packs.map { $0.list(["a", "b", "c"], conjunction: .or) } == ["a, b, or c", "a, b veya c", "a، b أو c"])
        #expect(
            packs.map { $0.listWithMore(["a", "b"], more: 3) } == [
                "a, b, and 3 more", "a, b ve 3 tane daha", "a، b، و٣ أخرى"
            ]
        )
        #expect(
            packs.map { $0.listWithMore(["a"], more: 12, conjunction: .or) } == [
                "a or 12 more", "a veya 12 tane daha", "a أو ١٢ أخرى"
            ]
        )
        #expect(packs.map { $0.listWithMore(["a", "b"], more: 0) } == ["a and b", "a ve b", "a وb"])
    }

    @Test func `a language's week starts on its own day`() {
        #expect([PantrixLocale.english, .turkish, .arabic].map(\.firstDayOfWeek) == [7, 1, 6])
        #expect(["tr-TR", "ar-EG", "en-GB", "de"].map { PantrixLocale($0).firstDayOfWeek } == [1, 6, 7, 7])
        #expect(PantrixLocale("de", firstDayOfWeek: 1).firstDayOfWeek == 1)
        #expect(
            ["ar", "he", "fa", "tr"].map { PantrixLocale($0).layoutDirection == .rightToLeft } == [
                true, true, true, false
            ]
        )
    }

    @Test func `a text is folded and searched as its language writes its small letters`() {
        #expect(PantrixLocale.turkish.fold("İzmir ISPARTA") == "izmir ısparta")
        #expect(PantrixLocale.english.fold("İzmir ISPARTA") == "izmir isparta")
        #expect(PantrixLocale("az").fold("ISPARTA") == "ısparta")
        #expect(PantrixLocale.turkish.contains("İzmir", "izm"))
        #expect(!PantrixLocale.turkish.contains("Isparta", "is"))
        #expect(PantrixLocale.english.contains("Isparta", "is"))
        #expect(PantrixLocale.english.contains("anything", ""))
    }

    @Test func `texts are in the order of their language's alphabet`() {
        let words = ["zeytin", "şeker", "öğle", "iğne", "ılık", "çilek", "Çay", "cam"]
        let alphabet = ["cam", "Çay", "çilek", "ılık", "iğne", "öğle", "şeker", "zeytin"]
        #expect(words.sorted(by: PantrixLocale.turkish.areInOrder) == alphabet)
        let letters = "abcçdefgğhıijklmnoöprsştuüvyz".map(String.init)
        #expect(letters.reversed().sorted(by: PantrixLocale.turkish.areInOrder) == letters)
        #expect(PantrixLocale.english.textOrder("ada", "Ada") == .orderedSame)
        #expect(PantrixLocale.turkish.textOrder("Çay", "çay") == .orderedSame)
        #expect(PantrixLocale.english.areInOrder("resume", "résumé"))
        #expect(PantrixLocale.english.areInOrder("an", "ant"))
        #expect(["c", "a", "b"].sorted(by: PantrixLocale("x-nothing").areInOrder) == ["a", "b", "c"])
    }
}

/// An app's own phrases, as short as they come.
private struct ShortTimeWords: PantrixTimeWords {
    let now = "0"
    func unit(_ unit: PantrixTimeUnit, count: Int) -> String { "" }
    func unitAgo(_ unit: PantrixTimeUnit, count: Int) -> String { "" }
    func unitFromNow(_ unit: PantrixTimeUnit, count: Int) -> String { "" }
    func last(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "-\(amount)" }
    func next(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "\(amount)" }
    func ago(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String { "-\(amount)" }
    func fromNow(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String { "\(amount)" }
    func roundTo(_ unit: PantrixTimeUnit) -> String { "" }
    func rounded(_ phrase: String, to unit: PantrixTimeUnit) -> String { phrase }
    func range(_ start: String, _ end: String) -> String { "\(start) \(end)" }
}

struct TimeWordsTests {
    private let english = PantrixStrings.english.timeWords
    private let turkish = PantrixStrings.turkish.timeWords
    private let arabic = PantrixStrings.arabic.timeWords

    @Test func `English puts an s on every count but one`() {
        #expect(english.last(15, .minutes) == "Last 15 minutes")
        #expect(english.last(1, .hours) == "Last 1 hour")
        #expect(english.next(2, .days) == "Next 2 days")
        #expect(english.ago(2, .hours, approximate: true) == "~ 2 hours ago")
        #expect(english.fromNow(1, .years, approximate: true) == "~ in 1 year")
        #expect(english.unit(.minutes, count: 1) == "minute")
        #expect(english.unit(.minutes, count: 0) == "minutes")
        #expect(english.unitFromNow(.seconds, count: 1) == "second from now")
        #expect(english.roundTo(.minutes) == "Round to the minute")
        #expect(english.rounded("Last 15 minutes", to: .minutes) == "Last 15 minutes, rounded to the minute")
        #expect(english.range("~ 2 hours ago", english.now) == "~ 2 hours ago to now")
    }

    @Test func `Turkish keeps a noun as it is after a number`() {
        #expect(turkish.last(15, .minutes) == "Son 15 dakika")
        #expect(turkish.next(2, .days) == "Önümüzdeki 2 gün")
        #expect(turkish.fromNow(3, .weeks, approximate: false) == "3 hafta sonra")
        #expect(turkish.unitAgo(.seconds, count: 30) == "saniye önce")
        #expect(turkish.roundTo(.hours) == "Saate yuvarla")
        #expect(turkish.rounded("Son 15 dakika", to: .minutes) == "Son 15 dakika, dakikaya yuvarlanmış")
        #expect(turkish.range("~ 2 saat önce", turkish.now) == "~ 2 saat önce – şimdi")
    }

    @Test func `Arabic says a count in the form it asks for`() {
        #expect(
            [1, 2, 3, 15, 100].map { arabic.last($0, .minutes) } == [
                "آخر دقيقة", "آخر دقيقتين", "آخر ٣ دقائق", "آخر ١٥ دقيقة", "آخر ١٠٠ دقيقة"
            ]
        )
        #expect(arabic.ago(15, .days, approximate: false) == "قبل ١٥ يومًا")
        #expect(arabic.ago(2, .hours, approximate: true) == "قبل حوالي ساعتين")
        #expect(arabic.fromNow(3, .weeks, approximate: false) == "بعد ٣ أسابيع")
        #expect(arabic.next(1, .hours) == "الساعة القادمة")
        #expect(arabic.next(2, .days) == "اليومين القادمين")
        #expect(arabic.next(5, .days) == "الـ٥ أيام القادمة")
        #expect(arabic.next(200, .days) == "الـ٢٠٠ يوم القادمة")
        #expect(arabic.unit(.minutes, count: 2) == "دقيقتان")
        #expect(arabic.unitAgo(.seconds, count: 3) == "ثوانٍ قبل الآن")
        #expect(arabic.unitFromNow(.hours, count: 1) == "ساعة من الآن")
        #expect(arabic.range("قبل ساعتين", arabic.now) == "من قبل ساعتين إلى الآن")
    }

    @Test func `the library's phrases write their numbers in the digits of their pack`() {
        let western = PantrixStrings.arabic.copy { $0.digits = PantrixStrings.english.digits }
        #expect(western.timeWords.ago(15, .days, approximate: false) == "قبل 15 يومًا")
        #expect(western.timeWords.next(5, .days) == "الـ5 أيام القادمة")
        #expect(western.timeWords.last(2, .hours) == "آخر ساعتين", "two of something takes no number")
        let eastern = PantrixStrings.english.copy { $0.digits = PantrixStrings.arabic.digits }
        #expect(eastern.timeWords.fromNow(15, .minutes, approximate: true) == "~ in ١٥ minutes")
        #expect(eastern == PantrixStrings.english.copy { $0.digits = PantrixStrings.arabic.digits })
    }

    @Test func `an app's own phrases are written as it writes them`() {
        let own = PantrixStrings.arabic.copy { $0.timeWords = ShortTimeWords() }
        #expect(own.timeWords.ago(15, .days, approximate: false) == "-15")
    }

    @Test func `every unit has words of its own`() {
        for words in [english, turkish, arabic] {
            for count in [1, 2, 5, 15, 100] {
                let units = PantrixTimeUnit.allCases.map { words.unit($0, count: count) }
                #expect(Set(units).count == units.count, "\(units)")
            }
            #expect(Set(PantrixTimeUnit.allCases.map(words.roundTo)).count == PantrixTimeUnit.allCases.count)
        }
    }
}
