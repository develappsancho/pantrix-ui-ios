Okunmak için dizilmiş kod: temanın kod yazısıyla, her satır kendi satırında, her parçası ne olduğunun renginde ve kopyalanmaya hazır. Bir belgedeki kullanım örneği, incelenen bir dosya, bir komut, iki sürümün farkı böyle gösterilir.

Blok gösterdiği dili bilmez. Kodu renklendiren, çağıranın verdiği parçalardır (`tokens`): metnin hangi harflerinin anahtar sözcük, hangilerinin metin, hangilerinin yorum olduğu. Bu sayfada onları Swift ile Kotlin okuyan kısa bir okuyucu verir; onu kullanan örneklerin kodunda durur. Parça verilmeyen kod tek renkle yazılır.

- **İki biçim.** `PantrixCodeBlock(_:)` bir metni gösterir. `PantrixCodeBlock(lines:)` satırları tek tek alır: her satır kendi parçalarını ve kendisi hakkında söyleneni taşır. Bir metnin satırlarını `PantrixCodeLine.lines(of:tokens:)` verir; ekran oradan başlar ve istediği satırı işaretler.
- **Parçalar.** On tür parça vardır: düz yazı, yorum, anahtar sözcük, tür, metin, sayı, noktalama, bir şeyin başına yazılan adlar (`@State`), bir üyenin ya da ayarın adı ve bir işaretleme dilinin öğe adı. Renkleri temanın rollerinden gelir; yorum ayrıca eğik yazılır. İki parça aynı harflerin üstündeyse sonra verilen boyar.
- **Başlık.** Kodun üstünde, söyleyecek bir şey oldukça bir başlık durur: `title`, çoğu zaman bir dosyanın adı; `language`, dilin adı; `icon`; ekranın `leading` ile başına, `trailing` ile sonuna koyduğu şey. Kopyalama düğmesi başlığın sonundadır; söyleyecek başka bir şey yoksa başlık da yoktur ve düğme kodun üstünde, kendi şeridinde durur.
- **Kopyalama.** Düğme kodun tamamını kopyalar, ekranda hangi parçası görünüyor olursa olsun. Kopyalayınca iki saniye bir onay işareti gösterir ve bunu VoiceOver'a da söyler; `onCopy` kodun panoya ulaşıp ulaşmadığını bildirir. Bir satıra uzun basmak da o satırı, bütün olarak, sistemin kendi menüsüyle kopyalar. `copyable: false` düğmeyi, `selectable: false` menüyü kaldırır.
- **Satır numaraları.** `lineNumbers` her satırın başına numarasını yazar; `firstLineNumber` ilk satırın numarasını verir: bir dosyadan alınmış bir parça, orada başladığı yerden başlar. Numaralar kopyalanmaz ve VoiceOver'a okunmaz.
- **Yana kayma.** Bloğa sığmayan satır bölünmez: kod yana kayar, satır numaraları yerinde durur. Girintisi kaybolan bir kod satırı okunmaz.
- **Bölünen satırlar.** `softWrap` ile uzun satır kendi altında sürer: sütunlardan çok sözcüklerin önemli olduğu dar bir ekran için.
- **Yükseklik.** `.frame(height:)` ile yükseklik verilen blokta kod o yüksekliğin içinde, yerinde duran başlığın altında kayar. Yükseklik verilmeyen blok, kayan bir sayfada, 300 satırı geçmiyorsa satırları kadar yüksektir; daha uzun kodda pencereden yüksek olmaz, onun içinde kayar ve yalnızca ekrandaki satırları kurar.
- **Kaydırma çubukları.** Kaydığı yerde blok iOS'un kendi ince çubuğunu gösterir: yan kenarında, yana kayan kodda alt kenarında da. Çubuk yalnızca kod kayarken görünür. Bir iPad'de izleme dörtgeni kodu parmak gibi kaydırır.
- **Satır işaretleri.** Bir satırın işareti (`PantrixCodeMark`) satırın arkasına tonunun rolünün yumuşak dolgusunu, sol kenarına rolün renginde bir çubuk çizer; `message` verilirse mesaj satırın altında durur. Altı ton vardır: `.primary`, `.info`, `.success`, `.warning`, `.danger` ve `.neutral`. İşaretli satırın tamamı, temanın o dolguyla eşlediği tek renkle yazılır.
- **Kodun yazısı.** `textStyle` kodu temanın `code`'undan başka bir stille yazar: dar bir sütunda daha küçük.
- **Yazı yönü.** Kod her dilde soldan sağa yazılır; başlığın sözleri ve bir işaretin mesajı uygulamanın yönündedir.
- **Renk.** Temanın kendi zeminlerinde her tür parçanın kendi rengi vardır. Temanın bir rol renginin üstünde kodun tamamı orada okunan tek renkle yazılır. `PantrixCodeBlockColors` ile verilen renk kullanılır, verilmeyen temanınki kalır.
- **Boyut.** Kod satırları sık durur: içlerinde basılan bir şey yoktur. Temanın kod yazısıyla bir satır 20 puntodur, üstünde ve altında birer punto vardır ve Dynamic Type ile büyür. Köşeler kartınkilerdir.
- **VoiceOver.** Kod satır satır okunur; satır numaraları geçilir. Bir işaretin mesajı satırından sonra, tek bir şey olarak okunur.
- **Otomasyon.** `tagKey` ile blok `CodeBlock_<tagKey>`, bir satırı `CodeBlock_<tagKey>.Line_<number>`, bir satırın altındaki mesaj `CodeBlock_<tagKey>.Note_<number>`, kopyalama düğmesi `CodeBlock_<tagKey>.Button_copy` olur. Bir kopyalama, panoya ulaşıp ulaşmadığıyla, `copy` olarak bildirilir. Koddan hiçbir şey bildirilmez.

## CodeBlockSnippet: Bir kod parçası
En yalın hâli: bir kod metni, onu renklendiren parçalar ve dilin adı. Blok dili bilmez; neyin anahtar sözcük, neyin metin, neyin yorum olduğunu `tokens` söyler. Burada onları sayfanın kendi kısa okuyucusu, kodun sonundaki `CodeReader`, verir.

Anahtar sözcükler temanın `primary`, türler `info`, metinler `success`, sayılar `warning`, `@` ile başlayan adlar `textSecondary` rengindedir; yorum da o renkte, ama eğik yazılır. Başlıktaki düğme kodun tamamını kopyalar ve iki saniye bir onay işareti gösterir.

## CodeBlockFile: Bir dosya, kendi yüksekliğinde
Bir dosya: `title` adını, `icon` başındaki ikonu, `lineNumbers` satır numaralarını verir. Bloğa `.frame(height:)` ile bir yükseklik verildi: kod onun içinde, yerinde duran başlığın altında kayar.

Sığmayan satır bölünmez. Kodu yana kaydır: satır numaraları yerinde durur, satırlar onların altından geçer. Kod kayarken alt kenarda görünen çubuk ne kadar gidildiğini söyler.

## CodeBlockFinding: Bir bulgu, ilgili satırın altında
Bir inceleme: bulgu, hakkında olduğu satırın altında durur. `lines` alan biçimde her satır kendi işaretini taşır; `PantrixCodeLine.lines(of:tokens:)` metnin satırlarını verir, ekran istediğini işaretler. Bir işaret satırın arkasına tonunun rolünün yumuşak dolgusunu, sol kenarına rolün renginde bir çubuk çizer; `message` satırın altında, tonun ikonundan sonra yazılır ve `source` sonunda durur.

İşaretli satır, temanın o dolguyla eşlediği tek renkle yazılır. `firstLineNumber` parçanın dosyada başladığı yeri verir: bulgunun satırı dosyadaki numarasını taşır.

## CodeBlockChanges: Eklenen ve çıkarılan satırlar
Mesajı olmayan bir işaret yalnızca bir banttır: iki sürümün farkında eklenen satırlar `.success`, çıkarılanlar `.danger` tonunda. Bandın ne demek olduğunu burada satırın başındaki `+` ve `-` de söyler: bir renk, onu göremeyene bir şey söylemez. VoiceOver'a satırla birlikte `description` söylenir: "Eklendi", "Çıkarıldı"; ekranda yazmaz.

## CodeBlockSteps: Bir kılavuzun adımları
İşaretler ekranın verisidir: bir kılavuzun hangi adımında olunduğu değişince başka satırlar öne çıkar. Burada her adım kendi satırlarını `.primary` tonuyla işaretler; adımı değiştir, bant öteki satırlara geçer.

## CodeBlockWrapped: Bölünen satırlar
Uzun bir komut. `softWrap` ile satır bloğa sığmadığı yerde kendi altında sürer ve blok yana kaymaz; kapalıyken komut tek satırdır ve kod yana kayar. Anahtarı çevir, ikisini karşılaştır.

Bölünen bir satır girintisini kaybeder: `softWrap` bir komut ya da bir günlük satırı için iyidir, girintisi anlam taşıyan kod için değil.

## CodeBlockCopy: Kopyalama ve başlığın sonu
`onCopy` düğmeye basıldıktan sonra, kodun panoya ulaşıp ulaşmadığıyla çağrılır: bunu kendi yoluyla söyleyen ekran burayı dinler. `trailing` başlığın sonuna, kopyalama düğmesinden önce ekranın kendi şeyini koyar: burada satır sayısı.

İkinci blokta `copyable` ve `selectable` kapalı, başlıkta duracak başka bir şey de yok: başlığı yoktur ve koda uzun basmak bir şey kopyalamaz.

## CodeBlockTabs: Başlıkta sekmeler
`leading` başlığın başına, ikondan ve başlıktan önce ekranın kendi şeyini koyar: burada aynı satırın iki biçimi arasında seçen iki sekme, bir belgeleme sayfasının iki dili için yaptığı gibi.

`textStyle` kodu temanın `code`'undan başka bir stille yazar: burada `caption` boyunda, kodun ailesiyle, dar bir sütun için. `style`'ın `headerLineWidth`'i başlığın altındaki çizginin kalınlığıdır; `headerHorizontalPadding` başlıktakileri kenara satırlardan daha yakın durdurur.

## CodeBlockInACard: Bir kartın içinde, kendi renkleriyle
Bloğun kendi dolgusu ve kenarı vardır: dolgu temanın `surface`'ı, kenar temanın `divider`'ıdır. İkisi de olan bir kartın içinde `colors` ikisini de saydam verir. Verilen renk kullanılır, verilmeyen temanınki kalır.

`style` bloğun geometrisini değiştirir; yalnızca verilen alanlar değişir. Burada satırlar kartın iç boşluğunun bittiği yerden başlasın diye `horizontalPadding` sıfır verildi.

## CodeBlockHandTokens: Elle yazılan parçalar
Blok bir dil okuyucusu taşımaz; parçaları uygulama verir. Okuyucusu olmayan kısa bir metnin parçaları elle de yazılır: her `PantrixCodeToken` satırdaki bir aralığın, `NSRange`'in saydığı gibi UTF-16 birimleriyle `start`'tan `end`'e, ne olduğudur (`PantrixCodeTokenKind`). Burada bir kabuk komutunun satırları doğrudan `PantrixCodeLine` olarak kuruldu: yorum `.comment`, komut `.keyword`, eylem `.stringLiteral`, seçenek `.type`.
