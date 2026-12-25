Yazılan ve değiştirilen kod: her uzunlukta bir metin, satır satır, her parçası ne olduğunun renginde, satırları numaralı. Bir ayar dosyası, bir sorgu kutusu, bir betik, bir JSON belgesi böyle düzenlenir.

Editör gösterdiği dili bilmez. Kodu renklendiren, çağıranın verdiği boyayıcıdır (`highlighter`): bir satırı, önceki satırın bittiği durumdan okur ve parçalarını söyler. Bu sayfada örneklerin çoğunu kısa bir JSON boyayıcısı renklendirir; onu kullanan örneklerin kodunda durur.

- **Durum.** Metin, seçim ve geçmiş bir `PantrixCodeEditorState`'tedir; ekran onu `@State` ile tutar. Durum metnin her satırının nerede başladığını bilir: uzun bir metin hemen açılır ve kısa bir metin gibi yazılır. Metni (`text`), satır sayısını (`lineCount`), bir satırı (`line(_:)`), bir yerin satırını (`lineOf(_:)`) ve bir satırın başını (`lineStart(_:)`) söyler; `revision` her değişiklikte artar. `revealLines(_:)` satırları imleci taşımadan ekrana getirir.
- **Uygulamanın değişiklikleri.** `replace(_:with:)` bir yeri değiştirir, `setText(_:)` metnin tamamını, `edit(_:)` birkaç yeri tek adımda; hepsi geri alınır. `undo()` ve `redo()` bir sözcüklük yazıyı birden geri alır ve yineler; `canUndo` ve `canRedo` yapılacak bir şey olup olmadığını söyler. Sistemin kendi yolları, `⌘Z`, sallama ve üç parmak, aynı geçmişten geçer.
- **Boyayıcı.** `PantrixCodeHighlighter`, bir satırı ve önceki satırın bittiği durumu alır, satırın parçalarını ve bittiği durumu (`PantrixCodeHighlight`) verir. Editör satırları iki kare arasında, azar azar okur; bir değişiklikten sonra yalnızca değişikliğin, sonraki satırın okunduğu durumu değiştirdiği yere kadar.
- **Sözdizimi.** `PantrixCodeSyntax` dilin parantezlerini, tırnaklarını ve yorumlarını söyler: yazılan parantez ve tırnak hemen kapanır (`closesPairs`), editörün koyduğu kapanış yazılınca üstünden geçilir; `⌘/` satırları yoruma alır.
- **Girinti.** `indent` bir girinti adımıdır: verilmezse iki boşluk; başka sayıda boşluk ya da bir sekme de olur. Tab girer, `⇧Tab` çıkar, bir seçimin satırları birlikte; Return satırın girintisini taşır, açılan bir parantezden sonra bir adım fazlasını.
- **Satır tuşları.** Bağlı bir klavyeyle `⌥↑` ve `⌥↓` satırları taşır, `⇧` ile kopyalar; `⇧⌘K` siler; `⇧⌘\` eşleşen paranteze gider.
- **İşaretler.** Bir satırın işareti (`lineMarks`) satırın arkasına tonunun dolgusunu, kenarına bir çubuk çizer; çubuğun kendi tonu (`bar`) olabilir ya da hiç çubuğu olmayabilir (`showBar`), numarasının önünde bir işareti (`gutter`) olabilir. İmleç işaretli bir satıra gelince satır kendi bandında kalır. Bir parçanın işareti (`PantrixCodeRangeMark`) altına dalgalı bir çizgi, satırının başına bir nokta koyar, ya da arkasını bir dolguyla boyar (`PantrixCodeRangeStyle`). Bir işaretin mesajı imleç oradayken görünür; bir parçanınki, bir işaretçi onun ya da mesajın kendisinin üstündeyken de: düğmelerine işaretçiyle basılır.
- **Bul ve değiştir.** `⌘F` bul çubuğunu açar, `⌥⌘F` değiştirme satırıyla; büyük-küçük harf, tam sözcük ve düzenli ifade orada seçilir. Bütün eşleşmeler metinde ve editörün kenarında birer çentikle işaretlenir. Uygulama çubuğu `find` ile açar, bir telefonda açması da gerekir; aynı işleri çubuksuz `findNext(_:)`, `findAll(_:)`, `replaceNext(_:with:)` ve `replaceAll(_:with:)` ile yapar.
- **Tuş satırı.** Editör odaktayken klavyenin üstünde bir tuş satırı durur: Tab, kod yazılan parantez ve işaretler, geri al, yinele ve oklar. Uygulama kendi satırını `keyRow` ile verir (`PantrixCodeKey`); boş bir liste satırı kaldırır.
- **Uzun satırlar.** Sığmayan satır bölünmez: kod yana kayar, satır numaraları yerinde durur. `softWrap` ile satır editörün genişliğinde alttan devam eder, numarası ilk sırasının yanında durur. Bir satır ne kadar uzun olursa olsun bütün olarak tutulur ve gösterilir.
- **Renk ve stil.** `PantrixCodeEditorColors` ile verilen renk kullanılır, verilmeyen temanınki kalır; `PantrixCodeEditorStyle` köşeleri, boşlukları ve kenarın kalınlığını değiştirir.
- **Klavye.** Tab girinti ekler; Escape'ten sonra Tab editörden çıkar: klavye onun içinde kalmaz.
- **VoiceOver.** Editörün adı `accessibilityLabel`'dır, verilmezse temanın dilinde "Kod düzenleyici". Bir işaretin mesajı ve bul çubuğunun sayacı değiştikçe söylenir; `description`'ı, imleç oraya gelince satırın sözlerinden sonra; satır numaraları okunmaz.
- **Otomasyon.** `tagKey` ile editörün metni `CodeEditor_<tagKey>`, bir işaretin mesajı `CodeEditor_<tagKey>.Note_<number>`, eylemleri `CodeEditor_<tagKey>.NoteAction_<n>`, bul alanı `CodeEditor_<tagKey>.TextField_find`, satırın tuşları `CodeEditor_<tagKey>.IconButton_<name>` ve `CodeEditor_<tagKey>.Button_text<place>` olur.

## CodeEditorJson: Bir JSON belgesi
Yorumlu bir JSON belgesi, sayfanın kendi boyayıcısıyla renklendirilmiş. Sözdizimi JSON'un parantezlerini, tek tırnağını ve yorumlarını söyler: `{` yazınca `}` hemen gelir, Return ikisinin arasına girintili bir satır açar, bağlı bir klavyeyle `⌘/` satırı yoruma alır.

Dördüncü satır bir uyarıyla işaretli, uygulamanın adı ise bir hatayla: imleci üstlerine getir, mesajları altlarında görünür. Bir iPad'de adın mesajı bir işaretçinin altında da görünür.

Hatanın mesajının altında iki eylem var (`PantrixCodeMark.actions`, `PantrixCodeMarkAction`): "Adı kısalt" adı düzeltir ve hata kalkar, "Kuralı göster" kuralı söyler. Bağlı bir klavyeyle, imleç hatanın içindeyken `⌘.` ilkini yapar.

## CodeEditorFind: Uygulamanın düğmeleriyle bul ve değiştir
Bul çubuğunu uygulama da açar: "Bul" yalnızca arama alanını, "Değiştir" değiştirme satırıyla, aranacak `TODO` ve yerine yazılacak `DONE` hazır. Çubuk açıkken bütün eşleşmeler metinde ve editörün kenarında işaretlidir.

Aynı işleri durum çubuksuz da yapar: "Sonraki" bir sonraki eşleşmeyi seçer, "Bitir" seçili eşleşmeyi değiştirip sonrakini seçer, "Hepsini bitir" hepsini tek bir geri alınacak adımda değiştirir. Altındaki sayı `findAll(_:)`'ındır.

## CodeEditorQuery: Kendi tuş satırıyla bir sorgu
Tek satırlık bir sorgu kutusu: satır numarası yok, sorgu yazı durduktan 300 ms sonra çalışır. Editör odaktayken klavyenin üstünde sorgunun kendi tuşları durur: JSONPath'in işaretleri, iki ok ve geri al.

## CodeEditorAppState: Durum uygulamanın elinde
Durum uygulamanın elindedir. "Geri al" ve "Yinele" editörün geçmişini kullanır ve yapılacak bir şey yokken kapalıdır. "Ayıklama ekle" iki yeri tek adımda değiştirir (`edit(_:)`), "Başa yorum" bir yere yazar (`replace(_:with:)`), "Sıfırla" metnin tamamını değiştirir (`setText(_:)`); üçü de geri alınır.

Altındaki satır imlecin satırını, sütununu ve satırın kendisini söyler: durum her satırın nerede başladığını bildiği için bunları hemen verir.

## CodeEditorReadOnly: Salt okunur bir dosya
Okunan ve kopyalanan ama değiştirilmeyen bir dosya: istenen parçası seçilir ve kopyalanır, bağlı bir klavyeyle `⌘F` onda arar. Bul çubuğunun burada değiştirme satırı yoktur, tuş satırı da çıkmaz; Tab editörden çıkar.

## CodeEditorCompare: İki sürümün farkı
Bir siparişin iki sürümünün farkı, tek metinde, okunmak için: değişen satır `.warning`, eklenen `.success`, çıkarılan `.danger` tonunda, numarasının önünde işaretiyle (`~`, `+`, `−`). Değişen değerin kendisi satırın içinde bir dolguyla durur (`PantrixCodeRangeStyle.highlight`). Gösterilen farkın satırı kendi tonunda kalır, çubuğu birincil renktedir (`bar`); öteki farkların satırları yalnızca bantlarındadır (`showBar`).

"Sonraki fark" ve "Önceki fark" bir farkı gösterir: `revealLines(_:)` satırını ekrana getirir, imleci ve seçimi taşımadan. İmleç işaretli bir satıra gelince satır kendi bandında kalır. Gösterilen farkın değeri ayrıca bir çerçeveyle durur (`PantrixCodeRangeStyle.current`).

İşareti VoiceOver okumaz: her farkın ne olduğunu satırın sözlerinden sonra söyler (`description`), editörün altında da sözle yazar.

## CodeEditorSoftWrap: Uzun satırlar alttan devam eder
Satırları uzun bir dosya: tek satırlık bir JSON nesnesi ve uzun bir açıklama. Satır kaydırma kapalıyken kod yana kayar; açıkken (`softWrap`) uzun satır editörün genişliğinde alttan devam eder, devamı kodun başladığı yerden başlar ve yanında numara olmaz.

## CodeEditorOwnLook: Kendi sözdizimi, renkleri ve stiliyle
Kendi sözdizimiyle bir INI dosyası: köşeli parantez bölümün adını, `#` yorumu açar; boyayıcısı örneğin kendisindedir. Girinti dört boşluktur, yazılan parantez kapanmaz. Tuş satırı Tab'ı, okları, geri alla yineleyi tutar ve `=` ekler.

Renkleri kendisinin: zemin temanın yumuşak `info` dolgusudur, kodun tamamı onun üstünde orada okunan tek renkle yazılır; imlecin satırı daha belirgindir. Stili köşesiz ve kalın kenarlıdır.

## CodeEditorLarge: Büyük bir belge
Elli bin satırlık bir belge: hemen açılır, kayar ve yazılır. Yalnızca ekrandaki satırlar ve çevrelerindeki birkaçı renklendirilir; boyayıcı gerisini iki kare arasında, azar azar okur ve hiçbir şey onu beklemez.
