Bileşenlerin kendiliğinden söyledikleri: "Kapat", "Yükleniyor", "Sayfa başına", VoiceOver'a söylenen her şey. Tema onları dilinden alır; uygulamanın kendi metinleri uygulamanındır.

- **Dil.** `PantrixLocale` bir dil, yazısının yönü ve haftasının başladığı gündür; `PantrixLocale("ar-EG")` yönü ve günü etiketten çıkarır. `PantrixTheme(locale:)` dili içindekilere verir, `theme.locale` en yakın temanınkidir. Dil verilmeyen tema uygulamanın dilini konuşur.
- **Sözler.** `PantrixStrings` bileşenlerin sözleridir. Türkçe, İngilizce ve Arapça paketleri gelir (`PantrixStrings.forLocale(_:)`); başka bir dil bir paketin `copy`'siyle verilir: `PantrixTheme(strings:)`.
- **Zamanın sözleri.** `PantrixTimeWords` zamanı sayan sözlerdir: "Son 15 dakika", "~ 2 saat önce", "3 gün sonra"; bir paketin `timeWords`'ü.

## LanguagePacks: Üç paket
Üç paketin sözleri: her satır bir paketin "Kapat"ı, "Yükleniyor"u ve bir sayıyı yazışı. Arapça kendi rakamlarıyla yazar. Paket dilden bulunur: `PantrixStrings.forLocale(PantrixLocale("ar-EG"))` Arapçanınkidir.

## LanguageOwnPack: Pantrix'in bilmediği bir dil
Pantrix'in paketi olmayan bir dil: Almanca. İçteki temaya `PantrixLocale("de-DE")` ve İngilizce paketin Almancaya çevrilmiş bir kopyası verildi. Sayfa boyu seçicisi sözlerini yeni paketten okur. Alttaki satır dili ve "Kapat"ı çevresindeki temadan okur (`theme.locale`, `theme.strings`).

## LanguageTimeWords: Zamanın sözleri
Zamanın sözleri üç dilde: bir aralık ("Son 15 dakika"), yaklaşık bir geçmiş ("~ 2 saat önce") ve bir gelecek ("3 gün sonra"). Türkçede sayıdan sonra ad tekil kalır, İngilizcede çoğul olur, Arapçada sayıya göre değişir.

## LanguageDateAndList: Bir tarih ve bir liste
Bir tarih ve birkaç ad, her paketin kendi kalıbıyla: `fullDate` haftanın günü olmadan ayın adıyla yazar ("28 Ekim 2026", "October 28, 2026"), `list` adları dilin bağlacıyla bir cümlede birleştirir ("Ada, Grace ve Alan"). Adlardan biri kastedildiğinde `conjunction: .or` dilin "veya"sını koyar ("Ada, Grace veya Alan"); `listWithMore` söylemediği adları sonda sayar ("Ada ve 2 tane daha"). Arapça kendi virgülünü ve bağlacını kullanır.

Son satır bir adı ne olduğuyla yan yana koyar (`named`): burada iki değer arasındaki bir aralık (`valueRange`), "Toplam: 200 – 300". Grafikler VoiceOver'a söylediklerini bu kalıplarla birleştirir.

## LanguageSearch: Dilin harfleriyle arama
Dilin harfleriyle aramak: `contains` iki metni dilin küçük harfleriyle karşılaştırır. Türkçede "İ"nin küçüğü "i", "I"nınki "ı"dır: "IŞIK" "ışık"ı bulur, İngilizcede bulmaz. `fold` bir metni o harflere bire bir çevirir; bir eşleşmenin yeri metinde de aynı yerdedir.
