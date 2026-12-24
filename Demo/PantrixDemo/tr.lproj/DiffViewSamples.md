İki metnin satır satır karşılaştırması: ikincinin birinciden çıkardığı, eklediği ve başka yazdığı satırlar, geniş görünümde yan yana, dar görünümde tek sütunda. İki sütun birlikte kayar. Bir dosyanın iki sürümü, bir ayarın değişikliği, bir yanıtın önceki hâliyle farkı böyle okunur.

- **Satırlar.** Çıkan satır danger rolünün yumuşak dolgusunda, önünde −; eklenen success rolününkinde, önünde +. Başka yazılan satır karşısındaki satırın hizasında durur; değişen sözcükleri aynı rolün daha koyu dolgusundadır. Bir metnin tek başına sahip olduğu satırın karşısı ince çizgilerle taranır.
- **Düzen.** `layout` görünümün kendi genişliğine göre, pencerenin eşikleriyle, `medium`'dan genişte yan yana, daha darda tek sütun dizer (`PantrixDiffLayout.adaptive`); `.sideBySide` ve `.unified` her zaman öyle dizer. Tek sütunda bir değişikliğin önce çıkan satırları, altında eklenenleri durur.
- **Katlanan satırlar.** Her değişikliğin önünde ve ardında `context` kadar, varsayılan üç, değişmeyen satır kalır; gerisi kaç satır olduğunu söyleyen tek bir satıra katlanır, ona basmak açar. `context: nil` hiçbir şeyi katlamaz.
- **Numaralar ve renkler.** Her satır kendi metnindeki numarasını taşır; tek sütunda değişmeyen satır iki numarayı birden. `highlighter` değişmeyen satırları bir kod düzenleyicisinin renkleriyle boyar; değişen satırlar dolgularının üstünde okunan tek renkle yazılır.
- **Uzun satırlar.** Sütununa sığmayan satır kendi altında sürer ve sıra uzun tarafın boyunu alır. `softWrap: false` iki sütunu yana birlikte kaydırır.
- **Değişiklikler.** `PantrixDiffViewState` görünümün durumudur, ekran onu `@State` ile tutar: `changes` değişiklikleri, her biri için iki metnin satırlarıyla verir; `scrollToChange(_:)` bir değişikliği en kısa yoldan ekrana getirir ve başında birincil renkte bir çubukla gösterir (`shownChange`). Bağlı bir klavyeyle, odak görünümdeyken `⌥↓` sonraki, `⌥↑` önceki değişikliğe gider; VoiceOver'a hangisi olduğu söylenir.
- **Başlıklar.** `beforeTitle` ve `afterTitle` iki metnin adlarını sütunlarının üstüne, tek sütunda ikisini aralarında bir okla yazar; satırın sonunda kaç satırın eklendiği ve çıktığı durur.
- **Hesap.** Fark `PantrixDiffLine.lines(from:to:)` ile, Myers'ın en kısa düzenlemesiyle bulunur: birkaç bin satırlık metinler hemen, daha uzunları ana aktörün dışında. Uygulama kendi farkını, örneğin bir belgenin anlamının karşılaştırmasını, `PantrixDiffLine` listesi olarak verir. `ignoreWhitespace` yalnızca boşlukları değişen satırları aynı sayar.
- **İşaretler.** Bir satırın iki tarafı da kendi işaretini taşır, `beforeMark` ve `afterMark`: bir incelemenin bulduğu sorun, okuyanın yönlendirildiği satır. İşaret bir kod bloğundaki gibi çizilir: tarafın başında bir çubuk, satırın altında mesajı, kaynağı ve eylemleri; değişmeyen satır işaretin bandında durur, çıkan ve eklenen satır kendi dolgusunu korur. İşaretli satır katlanmaz, bir değişiklik gibi `context` kadar satırla durur. Uygulama işaretleri `PantrixDiffLine.lines(from:to:)`'nun verdiği satırlara koyar.
- **Kopyalama.** Bir satıra uzun basmak onu, bütün olarak, sistemin kendi menüsüyle kopyalar; numaralar ve işaretler kopyalanmaz. `selectable: false` bunu kapatır.
- **VoiceOver.** Değişen satırın yazısından sonra hangi tarafı olduğu ve numarası söylenir: "Çıkan, satır 4". Değişmeyen satır bir kez okunur. Başlıkların özeti temanın sözleriyle okunur.
- **Otomasyon.** `tagKey` ile görünüm `DiffView_<tagKey>`, bir satır `Row_<line>`, tek sütunda bir değişen satırın iki tarafı `Row_<line>_before` ve `Row_<line>_after`, katlanan satır `Fold_<line>`, başlıklar `Header_titles`, bir işaretin mesajı `Note_<line>_before` ya da `Note_<line>_after`, eylemleri `NoteAction_<line>_<side>_<n>` olur. Açılan katlanmış satır `expand`, tuşlarla gidilen değişiklik `change` olarak bildirilir.
- **Stil ve renk.** `PantrixDiffViewStyle` boşlukları, kenarı ve çubuğu, `PantrixDiffViewColors` dolguları, yazıları ve kod renklerini verir; verilmeyen temanınki kalır.

## DiffViewTwoVersions: Bir dosyanın iki sürümü
Bir ayar dosyasının iki sürümü, adlarıyla. `age` satırı başka yazılmış, `city` çıkmış, `team` ve onunla birlikte `active`'in ardındaki virgül eklenmiş; geri kalanı aynı. Değişmeyen satırlar sayfanın kendi kısa JSON boyayıcısıyla renklenir. Görünüm genişse yan yana, darsa tek sütundur.

## DiffViewUnified: Tek sütun
Aynı iki sürüm tek sütunda: bir değişikliğin önce çıkan satırları, altında eklenenler; değişmeyen her satırda iki metnin numarası birden.

## DiffViewChanges: Değişikliklere gitmek
Uzun bir metin, yüksekliği verilmiş bir yerde: altmış satırda üç değişiklik. Her değişikliğin önünde ve ardında üç satır kalır, arada kalanlar "Değişmeyen satır" satırına katlanır; birine bas, açılır.

Düğmeler durumun `changes` listesindendir: birine bas, görünüm o değişikliğe en kısa yoldan kayar ve onu başında bir çubukla gösterir. Bağlı bir klavyeyle, odak görünümdeyken `⌥↓` da sonrakine gider.

## DiffViewOwnLines: Uygulamanın kendi farkı
Uygulamanın kendi farkı: iki belgenin anlamını karşılaştıran bir uygulama, satırları `PantrixDiffLine` olarak verir. Burada anahtarların sırası fark sayılmamış; yalnızca `total`'ın değeri değişmiş ve `note` eklenmiş.

## DiffViewMarks: Satırlardaki bulgular
Bir incelemenin bulguları, satırlarında. `PantrixDiffLine.lines(from:to:)`'nun verdiği satırlar `afterMark`'ları verilerek işaretlenir: eklenen `team` satırının başında danger çubuğu, altında mesajı, kaynağı ve bir eylemi; değişmeyen `name` satırı info bandında, mesajıyla. Eyleme bas, olay aşağıya yazılır.

## DiffViewWhitespace: Boşluklar ve bölünmeyen satırlar
`ignoreWhitespace` açıkken yalnızca girintisi değişen satırlar aynı sayılır, ama yazıldıkları gibi gösterilir. `softWrap` kapalıyken uzun satırlar tek satırda kalır ve iki sütun yana birlikte kayar. `PantrixDiffLine.lines(from:to:ignoreWhitespace:)` aynı farkı görünümün dışında hesaplar: burada kaç satırın değiştiğini söylemek için.

## DiffViewOwnLook: Kendi renkleri ve stili
Kendi renkleri ve stili: çıkan ve eklenen satırlar uygulamanın rengiyle, gösterilen değişikliğin çubuğu daha kalın, kodun önünde daha çok boşluk, satır numaraları yok.
