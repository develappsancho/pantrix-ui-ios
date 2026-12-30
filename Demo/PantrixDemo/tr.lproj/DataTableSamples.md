Kayıtları satır satır, değerlerini kolon kolon gösteren tablo: siparişler, kullanıcılar, faturalar. Başlığı satırları sıralar, kutuları satırları seçtirir, satırları açılır, kolonları yerinde durur ya da yana kayar; dar bir yerde kayıtların listesine döner.

Satırlar çağıranındır. Tablo `rows` ile verilen satırları verildikleri sırayla gösterir ve kendiliğinden hiçbir şeyi değiştirmez: bir başlığa basılınca istenen sırayı `sort` bağına, bir kutuya basılınca seçilecek satırları `selected`'a, bir oka basılınca açılacak satırları `expanded`'a yazar. Aynı tablo böylece hem ekranın elinde tuttuğu ve kendi sıraladığı satırları, hem de sunucunun sıralayıp sayfa sayfa gönderdiği satırları gösterir.

- **Kolonlar.** Bir kolon `PantrixDataTableColumn` ile tanımlanır: anahtarı (`key`), başlığı (`header`) ve bir satırın o kolonda ne gösterdiği (`cell`). Düz yazı gösteren kolon `.text` ile kısaca yazılır: uzun yazı üç noktayla kesilir. Hücre herhangi bir görünüm olabilir: bir rozet, bir düğme, bir avatar.
- **Genişlik.** `width` verilen kolon o genişliktedir. Verilmeyenler kalan yeri `weight` paylarına göre bölüşür ve `minWidth`'ten, o da verilmediyse stilin `columnMinWidth`'inden dar olmaz. `alignment` başlığı ve değerleri kolonun bir yanına yaslar: sayılar sona yaslanır ki basamakları alt alta gelsin.
- **Yana kaydırma.** Kolonlar en dar hâlleriyle de tabloya sığmıyorsa tablo yana kayar: bir parmakla ya da dokunma yüzeyinde iki parmakla sürükleyerek. Yukarı aşağı sürükleme yine sayfanındır. Tablo kayarken dibindeki ince bir çubuk nerede olduğunu gösterir.
- **Sabit kolonlar.** `pin: .start` kolonu tablonun başında, `pin: .end` sonunda tutar: ötekiler onların altından kayar. Kayan bir tablonun beşte üçünden çoğu yerinde duracaksa sabit kolonlar da ötekilerle kayar, yalnızca kutular ve oklar yerinde kalır.
- **Sıralama.** `sortable: true` ya da bir `comparator` verilen kolonun başlığı bir düğmedir. İlk basış küçükten büyüğe, ikincisi büyükten küçüğe sıralar, üçüncüsü sırayı kaldırır. Ok yukarıyı gösteriyorsa küçük olan öndedir. `multiSort: true` basılan kolonu sıraya ekler: satırlar ilk kolona göre dizilir, onun eşit saydıklarını sonraki ayırır; başlıklarda kolonun sıradaki yeri yazar. Satırları sıralamak çağıranın işidir: `sort.comparator(columns)` kolonların karşılaştırıcılarından tek bir karşılaştırıcı kurar. Yazı kolonu, bir dilin alfabesine göre sıralansın diye `textOrder` alır: `theme.locale.textOrder` temanın dilininkidir.
- **Seçim.** `selected` bağı verilen tablonun her satırında bir kutu vardır; seçili satırların anahtarlarını bağ tutar. Başlıktaki kutu gösterilen satırların hepsini seçer ya da bırakır ve başka sayfalarda seçilmiş olanlara dokunmaz; bir kısmı seçiliyken çizgilidir. `selection: .single` kutuların yerine radyo düğmeleri koyar: bir satır seçilince öteki bırakılır.
- **Açılan satırlar.** `rowDetail` ve bir `expanded` bağı verilen tablonun her satırında bir ok vardır: basılınca satırın altında, tablonun genişliğinde ayrıntısı açılır. Açık satırların anahtarlarını bağ tutar. Ok satırın sonunda durur ve kolonlar kayarken yerinde kalır; `PantrixDataTableStyle(expander: .start)` onu başa alır. `expansion: .single` aynı anda tek satırı açık tutar.
- **Basılan satırlar.** `onRowClick` her satırı tablonun genişliğinde bir düğme yapar.
- **Kapalı satırlar.** `rowEnabled` bir satırı kapatır: soluk çizilir, seçilemez ve basılamaz, başlıktaki kutu onu ne seçer ne bırakır. Oku onu yine de açar; hücrelerindeki düğmeleri kapatmak çağıranın işidir.
- **Tonlar.** `rowTone` bir satırı temanın rollerinden birinin yumuşak dolgusuna yatırır ve yazısını o dolguyla eşlenen renge çevirir; bir kolonun `tone`'u başlığını boyar. Rengin söylediği satırda sözle de yazılmalıdır.
- **Yükseklik.** Yüksekliği verilmeyen tablo satırları kadar yüksektir: kayan bir sayfadaki bir sayfa satır içindir, ve başlığı sayfayla birlikte kayar. SwiftUI'ın `frame`'iyle yükseklik verilen tablonun başlığı yerinde durur, yer kalmayan satırlar altında kayar; birkaç satırlık bir tablo yine satırları kadar yüksektir, `PantrixDataTableStyle(fillsHeight: true)` verilirse o yüksekliğin tamamını kaplar ve ayağı dipte durur. Yüzden çok satırı olan bir tablo pencereden uzun olmaz ve yalnızca görünen satırları kurar: binlercesini taşır.
- **Durum.** Kolonların nereye kaydırıldığı ve onlara verilen genişlikler bir `PantrixDataTableState`'te durur. Ekran onu bir `@State` içinde kendi tutarsa genişlikleri okur, saklar, sıfırlar (`columnWidths`) ve bir kolonu ya da bir satırı görünür yere getirir (`scrollToColumn`, `scrollToRow`).
- **Dar yerde.** `layout: .auto` tablosu, kendi genişliği stilin `compactWidth`'inden (600 punto) dar olduğunda kayıtların listesidir: her satır bir blok, her değerin önünde kolonunun adı. Kutular, oklar ve sıralama kalır. `showInList: false` bir kolonu listenin dışında tutar; `listContent` bir kaydı kendi bildiği gibi çizer.
- **Yüklenirken ve boşken.** `loading: true` satırların yerine, tablonun kolonlarında, iskelet satırları koyar; kaç tane olacağını `loadingRows` söyler. Satırı olmayan tablo temanın "Satır yok" sözünü ya da `empty` ile verileni gösterir.
- **Araç çubuğu ve ayak.** `toolbar` başlığın üstünde, `footer` satırların altında, tablonun kenarının içinde durur: bir başlık ve seçilenlerle yapılacak iş; bir `PantrixPagination`.
- **Görünüm.** `variant: .plain` satırların arasına birer çizgi çeker, `.bordered` tablonun çevresine bir kenar daha, `.grid` kolonların arasına da çizgi çeker. `striped: true` her iki satırdan birini soluk bir dolguya yatırır. Stilin `rowDash`'i satırların arasındaki çizgiyi kesikli çizer, `edgePadding`'i tablonun yanlarına hücrelerin arasındakinden başka bir pay bırakır.
- **Sessiz satırlar ve yayılan hücreler.** `rowQuiet` bir satırı kapalı bir satır kadar soluk çizer ama basılır ve açılır. Bir kolonun `span`'i o satırdaki hücresini arkasındaki kolonlara da yayar: bir satırın neden sayısı olmadığını onların yerine yazar.
- **Genişliği değişen kolonlar.** `resizable: true` verilen kolonun başlığının sonu imleçle sürüklenir: bir iPad'de fareyle ya da dokunma yüzeyiyle. Bağlı bir klavyede, o uç odaktayken ok tuşları kolonu genişletir ya da daraltır; VoiceOver'a genişlik, ayarlayabileceği bir değer olarak söylenir. Parmak için sürüklenecek bir tutamak yoktur.
- **Kolonları seçtirme.** Hangi kolonların hangi sırayla görüneceği `columns` dizisinin kendisidir: bir kolonu gizleyen ya da yerini değiştiren ekran tabloya başka bir dizi verir.
- **Başlıkların yazısı.** `headerTextStyle` başlıkların yazı stilidir. Başlıklar yazıldıkları gibi yazılır: küçük, aralıklı büyük harfler isteyen tablo stili verir ve başlıklarını büyük harfle yazar.
- **Sıralamanın işaretleri.** Stilin `sortMark`'ı sıralayan her başlığa, satırlar ona göre dizili değilken de iki yönlü bir işaret koyar; `sortArrowPlace` oku sona yaslanan kolonlarda da adın ardına alır. Satırların dizildiği kolonun adı `PantrixDataTableColors`'ın `sortedHeaderContent`'iyle ve `sortedHeaderTextStyle`'la yazılır.
- **Satırın dolgusu ve oku.** `rowFill` bir satırı uygulamanın kendi rengine yatırır, yazısını tablonunki gibi bırakır. Stilin `expanderChevron`'ı satırı açan oku satır boyunca baktırır; satır açılınca ok aşağı döner.
- **Satırın başındaki işaret.** `rowAccent` satırın başına, seçim kutusundan önce, tonun rolünün renginde ince bir çizgi koyar: bütün satırı boyamadan bir durumu işaretler. Genişliği, satırın üstünden ve altından uzaklığı ve köşeleri stilin `accentWidth`, `accentInset` ve `accentCorner`'ıdır.
- **Satır grupları.** `rowGroup` bir satırın hangi grupta olduğunu bir `PantrixDataTableGroup` ile söyler: anahtarı, adı ve istenirse sayısı. Art arda gelen satırların üstünde grubun başlığı durur, tabloyu boydan boya geçer. Başlık bir satır değildir: seçilmez, sıralanmaz, sayılmaz; VoiceOver onu başlık olarak okur. `groupHeader` başlığın içini uygulamaya çizdirir.
- **İçeriği kadar kolonlar.** `fitsContent: true` verilen kolon başlığı, okunun yeriyle, ve en geniş hücresi kadar geniştir; kalanı paylaşan kolonlara kalır. Tablo bunun için her satırın hücresini bir kez daha, görünmeden ölçer: bir sayfa satır içindir, binlercesi için değil.
- **Renkler.** `PantrixDataTableColors` tablonun dolgusunu, yazısını, başlığın şeridini ve yazısını, satırların şeridini, seçili satırın dolgusunu ve çizgileri ayrı ayrı boyar; verilmeyen temanınkidir.
- **Klavye.** Tam Klavye Erişimi'nde Tab sıralayan başlıklardan, kutulardan, oklardan, basılan satırlardan ve hücrelerin içindekilerden geçer; odak görünmeyen bir kolondakine gelince tablo oraya kayar. Basılacak bir şey tutmayan hücre durak değildir: bu, okunan ve üstünde iş yapılan bir tablodur, hücre hücre gezilen bir ızgara değil. Görünenden çok satır ya da kolon varken satırların kendisi de bir duraktır: oklar onları kaydırır, Page Up ile Page Down görünen kadar, Home ile End ilk ve son satıra.
- **VoiceOver.** Bir başlık, başlık olduğunu ve satırların kolonuna göre nasıl sıralandığını söyler. `rowLabel` verilirse bir satırın kutusu ve oku satırın adıyla okunur: "Ada Lovelace satırını seç". Bir hücre tek parça, ardından kolonunun adıyla, basılan bir satır da bütün yazılarını söyleyen tek bir düğme olarak okunur.
- **Otomasyon.** `tagKey` verilen tablo `DataTable_<tagKey>` olur ve parçaları onun içinde adlandırılır: `Header_<kolon>`, `Row_<satır>`, `Cell_<satır>/<kolon>`, `Select_<satır>`, `Toggle_<satır>`, `Detail_<satır>`, `Group_<grup>`. Basışlar `DataTable` olayı olarak bildirilir: `sort`, `select`, `selectAll`, `expand`, `collapse`, `open`.

## DataTablePlain: Satırlar ve kolonlar
En yalın hâli: satırlar (`rows`) ve kolonlar (`columns`). Dört kolonun dördü de düz yazıdır ve `.text` ile yazılır; adet ve tutar sona yaslanır ki basamakları alt alta gelsin.

Kolonlara genişlik verilmedi: tablonun genişliğini eşit paylaşırlar. Tablo dar bir yerdeyse, dik tutulan bir iPhone'da, kendiliğinden kayıtların listesine döner: her sipariş bir blok olur ve her değerin önünde kolonunun adı yazar.

Her başlığın altında, daha küçük yazıyla, kolonun değerlerinin türü yazar: `subtitle`. VoiceOver onu başlıktan sonra okur. Kayıtların listesinde yalnızca başlık yazar.

## DataTableSelectedCell: Seçili hücre
Seçili bir hücre (`selectedCell`): bir belgenin metnindeki imlecin tabloda gösterdiği değer, `$.orders[2].total`. Hücre temanın birincil renginde bir çerçeveyle durur, satırının yüksekliğinde; kayıtların listesinde çerçeve değeri ve kolonunun adını birlikte sarar. VoiceOver'a seçili olduğu söylenir. Bir satıra bas: çerçeve o satıra geçer; kolonu üstteki segment seçer. Ok tuşları hücreden hücreye gitmez: tablo okumak içindir, hücreleri dolaşılan bir ızgara değil.

## DataTableSorted: Başlığa basarak sıralama
`sortable: true` verilen kolonun başlığı bir düğmedir. Bir başlığa bas: satırlar o kolona göre küçükten büyüğe dizilir ve başlığın yanında yukarıyı gösteren bir ok belirir. Yeniden bas: büyükten küçüğe. Üçüncü basış sırayı kaldırır ve satırlar verildikleri sıraya döner.

Sıra, `sort`'un bağlandığı ekranın durumudur; tablo oraya yalnızca istenen sırayı yazar. Satırları sıralamak da ekranın işidir: `sort.comparator(columns)` kolonların karşılaştırıcılarından tek bir karşılaştırıcı kurar. Yazı kolonları yazılarına göre, büyük küçük harf ayırmadan ve dilin alfabesine göre sıralanır (`textOrder`, `theme.locale.textOrder`): Müşteri'ye bas, "İpek Güneş" "Emre Koç" ile "Kerem Aksoy" arasına girer. Verilmeseydi harfler kodlarıyla karşılaştırılırdı ve "Ç" ya da "Ş" ile başlayan bir ad, "Z" ile başlayanlardan sonraya düşerdi. Adet ve tutar sayıdır ve kendi karşılaştırıcılarını verir: yazı olarak "10", "9"dan önce gelirdi.

"Birden çok kolon" açıkken basılan kolon sıraya eklenir: önce sırayı kaldır, sonra Şehir'e ve Tutar'a bas. Siparişler şehirlere göre dizilir, aynı şehirdekiler tutarlarına göre; başlıklarda kolonun sıradaki yeri yazar.

## DataTableSelected: Satır seçme ve araç çubuğu
`selected` bağı verilen tablonun her satırında bir kutu vardır. Seçili satırların anahtarları ekranın durumudur; satırları birbirinden `rowKey` ayırır. Başlıktaki kutu satırların hepsini seçer ya da bırakır; bir kısmı seçiliyken çizgilidir.

Tablonun üstündeki araç çubuğu (`toolbar`) kaç satırın seçildiğini temanın sözleriyle yazar (`theme.strings.selectedCount`) ve seçilenleri bırakan bir düğme taşır. `rowLabel` kutuları VoiceOver'a satırın adıyla okutur: "Deniz Arslan satırını seç".

"Tek satır" açıkken kutuların yerini radyo düğmeleri alır (`selection: .single`): bir satır seçilince öteki bırakılır ve başlıkta kutu kalmaz.

## DataTableExpandable: Açılan ve basılan satırlar
`rowDetail` ve bir `expanded` bağı verilen tablonun her satırının sonunda bir ok vardır. Oka bas: satırın altında, tablonun genişliğinde ayrıntısı açılır ve ok döner; yeniden basınca kapanır. Açık satırların anahtarları ekranın durumudur: ekran bir satırı kendisi de açabilir, buradaki üçüncüsü gibi.

`onRowClick` satırın kendisini de bir düğme yapar: satıra basınca hangi siparişin açıldığı kartın "Son olay" satırına yazılır. Ok ve satır ayrı ayrı basılır.

## DataTablePinned: Sabit kolonlar ve yana kaydırma
Kolonların her birine genişlik verildi ve toplamları tablodan geniş: tablo yana kayar. Parmakla ya da dokunma yüzeyinde iki parmakla sürükle.

Müşteri kolonu başa, düğmenin kolonu sona sabitlendi (`pin`): ötekiler onların altından kayar ve bir şey altlarına girdiğinde kenarlarında birer çizgi belirir. Dik tutulan bir iPhone'da sabit kolonlar tablonun beşte üçünden çoğunu tutardı: orada onlar da ötekilerle kayar.

Bir iPad'de Şehir ve Durum kolonlarının başlıklarının sonu imleçle sürüklenir (`resizable`): kolon genişler ya da daralır ve tablo o genişliği tutar. Bağlı bir klavyede, başlığın sonu odaktayken sağ ve sol ok tuşları aynı işi yapar; VoiceOver genişliği bir değer olarak ayarlar.

Tablonun durumunu ekran tutuyor (`PantrixDataTableState`). "Tutar'a kaydır" kolonları o kolon görünene kadar kaydırır (`scrollToColumn`); "Genişlikleri sıfırla" sürüklenen genişlikleri bırakır (`columnWidths`).

Örnek her genişlikte tablodur (`layout: .table`): dar yerde listeye dönmez.

## DataTablePaged: Sayfa sayfa, yüklenirken iskeletle
Sunucudan sayfa sayfa gelen bir liste: tablo yalnızca ekrandaki sayfanın satırlarını bilir. Ayağında (`footer`) hangi siparişlerin göründüğü, temanın sözleriyle (`theme.strings.rowRange`), ve bir `PantrixPagination` durur.

Başka bir sayfaya git: satırlar gelene kadar tablo yüklenir (`loading`) ve satırların yerinde, tablonun kolonlarında, iskelet satırları durur; başlık ve ayak kalır. Burada bekleme yarım saniyelik bir gecikmeyle taklit ediliyor; "Yüklenirken tut" iskeleti bakmak için yerinde tutar.

Tabloya yükseklik verildi (320 punto): yer kalmayan satırlar, yerinde duran başlığın ve ayağın arasında kayar. Son sayfada iki sipariş vardır ve `PantrixDataTableStyle(fillsHeight: true)` tabloyu orada da ötekilerdeki kadar yüksek tutar: boş yer satırların altında kalır, ayak basıldığı yerde durur.

## DataTableEmpty: Satırı olmayan tablo
Satırı olmayan tablo. İlkine bir şey verilmedi: temanın sözü yazar, "Satır yok". İkincisi kendi içeriğini verir (`empty`): ne olduğunu söyleyen bir yazı ve ne yapılacağını söyleyen bir düğme. Tablonun başlığı kalır, ikisi de birkaç satır yüksekliğindedir: bir süzgecin boşalttığı tablo katlanıp yok olmaz.

Bütün satırları seçen kutu, seçilecek satır olmadığı için basılmaz.

## DataTableVariants: Görünümler, şeritler ve renkler
Aynı tablonun üç görünümü. `.plain` satırların arasına birer çizgi çeker ve çevresine bir şey çizmez: bir kartın içindeki tablo için. `.bordered` tablonun çevresine, stilin şekliyle, bir kenar çeker. `.grid` kolonların arasına da çizgi çeker: gözün satır boyunca olduğu kadar kolon boyunca da okuduğu sık bir rapor için. Örnek her genişlikte tablodur (`layout: .table`): kayıtların listesinde ne arasına çizgi çekilecek kolon ne de başlık vardır.

"Şeritli" her iki satırdan birini soluk bir dolguya yatırır (`striped`): geniş bir tabloda göz satırını yitirmez. "Başlık şeridi" başlığın arkasına temanın nötr dolgusunu koyar (`PantrixDataTableColors(headerContainer:)`); başlığın yazısı temanın o dolguyla eşleştirdiği renge döner.

## DataTableAsList: Dar yerde kayıtların listesi
Aynı satırlar, üç düzende. `.auto` tablonun kendi genişliğine bakar: 600 puntodan darsa liste, değilse tablo. `.table` her genişlikte tablodur: kolonlar en dar hâllerini korur ve tablo yana kayar. `.list` her genişlikte listedir.

Listede her sipariş bir bloktur ve her değerin önünde kolonunun adı yazar. Kutular ve sıralama kalır: listenin üstündeki şeritte hepsini seçen kutu ve sıralanabilen kolonların adları durur.

Düzeni pencere değil, tabloya kalan genişlik belirler: geniş bir ekranın dar bir panelindeki tablo da listedir.

## DataTableTones: Tonlar ve kapalı satırlar
`rowTone` bir satırı temanın rollerinden birinin yumuşak dolgusuna yatırır: iptal edilen siparişler tehlike, hazırlananlar uyarı tonundadır, ve satırın yazısı temanın o dolguyla eşlediği renge döner. Ton şeridin üstündedir; seçili satırın boyası tonun da üstüne gelir. Rengin söylediğini Durum kolonu sözle de söyler: renk, görmeyene bir şey söylemez.

Bir kolonun `tone`'u başlığını boyar: tabloda Tutar başlığı bilgi tonundadır. Kayıtların listesinde boyanacak başlık yoktur.

Teslim edilen siparişler kapalıdır (`rowEnabled`): soluk çizilirler, kutuları basılmaz ve hepsinin üstündeki kutu onları ne seçer ne bırakır. O kutuya bas: yalnızca açık satırlar seçilir.

## DataTableColumnsChosen: Kolonları seçtirme
Hangi kolonların, hangi sırayla görüneceği `columns` dizisinin kendisidir: bir kolonu gizlemek onu diziden çıkarmak, yerini değiştirmek diziyi yeniden sıralamaktır. Tablo bunun için ayrı bir şey tutmaz.

Üstteki çoklu seçim kutusu gösterilecek kolonları seçtirir; tablo, kolonların tamamından seçilenleri alır. Seçim ekranın durumudur: saklanırsa kullanıcı tabloyu bıraktığı gibi bulur.

## DataTableOwnStyle: Kendi stiliyle sık satırlar
Kendi stiliyle sık bir tablo: `PantrixDataTableStyle` satırların ve başlığın en az yüksekliğini, hücrelerin iç boşluğunu ve kenarın köşesini verir. İçinde bir kutu ya da ok olan satır, stil ne derse desin, bir parmağa gereken 44 puntodan alçak olmaz. `layout: .table` üç kolonu bir iPhone'da da tablo tutar: sığarlar.

## DataTableEdgeQuietSpan: Kenar payı, sessiz satırlar ve yayılan hücre
Bir kartın içinde, kenarlarına kolonların arasındaki boşluktan geniş yer bırakan bir tablo: `edgePadding` tablonun iki yanındaki boşluktur, `cellPadding` her hücrenin kendi boşluğu. Başlığın dolgusu ve çizgiler yine kenarlara kadar uzanır. `rowDash` satırların arasındaki çizgiyi kesiklere böler; başlığın çizgisi düz kalır.

Teslim edilen siparişler sessizdir (`rowQuiet`): soluk çizilirler ama kapalı değildir, satıra basmak onları da açar. İptal edilen siparişin durum hücresi tutarın kolonuna da yayılır (`span`): tutar yerine neden olmadığını yazar.

## DataTableReport: Raporun başlıkları ve dolgulu satırlar
Bir raporun tablosu. Sıralayan her başlık, satırlar ona göre dizili değilken de iki yönlü bir işaret taşır (`sortMark: .always`). Satırların dizildiği kolonun adı ve oku birincil renkte (`sortedHeaderContent`) ve daha kalın (`sortedHeaderTextStyle`) yazılır. Ok, sona yaslanan Adet ve Tutar'da da adın ardında durur (`sortArrowPlace: .afterName`).

Tablo temanın yüzeyinde durur, iptal edilen siparişler sayfanın zeminine yatar (`rowFill`): yazıları tablonunki gibi kalır. Satırın başındaki ok satır boyunca bakar ve satır açılınca aşağı döner (`expanderChevron: .along`).

Adet ve Tutar içerikleri kadar geniştir (`fitsContent: true`): başlıkları, okun yeriyle, ve en geniş değerleri kadar; kalan yer Müşteri, Şehir ve Durum'a kalır. Örnek her genişlikte tablodur (`layout: .table`), çünkü kayıtların listesinde bunların hiçbiri yoktur.

## DataTableAccents: Satırın başındaki işaret
Her siparişin durumu satırın başında ince bir çizgiyle de durur (`rowAccent`): iptal edilen kırmızı, hazırlanan turuncu, teslim edilen yeşil; yoldaki siparişin çizgisi yoktur. Çizgi satırın kenarında, seçim kutusundan önce durur ve satırın zeminini değiştirmez: `rowTone` bütün satırı boyar, `rowAccent` yalnızca başını işaretler.

Çizginin genişliği, satırın üstünden ve altından uzaklığı ve kenardan uzak köşelerinin yuvarlaklığı stilden gelir (`accentWidth`, `accentInset`, `accentCorner`); verilmezse 3 punto genişliğinde, satır boyunca ve köşesi düzdür. Dar bir yerde kayıtların listesinde de her kaydın başında durur, sağdan sola dillerde sağdadır. Çizgi yalnızca çizilir: ne anlama geldiğini satırın Durum hücresi söyler.

## DataTableGroups: Satır grupları
Siparişler iki gruba ayrılır: açık olanlar ve sonuçlananlar. `rowGroup` her satırın grubunu bir `PantrixDataTableGroup` ile söyler: anahtarı (`key`), adı (`header`) ve sayısı (`count`). Tablo, art arda gelen satırların üstüne grubun başlığını kendisi yazar. Sayıyı uygulama verir: gösterilen satırlar bir sayfa olabilir.

Satırları gruplarına göre dizmek uygulamanın işidir. Burada önce açık olanlar gelir ve basılan başlık her grubu kendi içinde sıralar: Tutar'a bas. Başlıktaki kutu satırları seçer, grupların başlıklarını değil. Dar bir ekranda, kayıtların listesinde de aynı başlıklar durur.

## DataTableOwnGroupHeader: Kendi grup başlığın
Başlığın içini uygulama çizer (`groupHeader`): bir günün siparişlerinin üstünde günün adı ve o günün toplamı durur. Slot grubu ve başlığın altındaki satırları alır; ne çizerse çizsin VoiceOver onu başlık olarak okur.

Başlık en az bir satır kadar yüksektir; burada stilin `groupMinHeight`'ı onu alçaltır, satırlar olduğu gibi kalır. Tablonun yüksekliği söylendiği için satırları kendi içinde kayar ve başlıklar onlarla birlikte gider.

## DataTableProjects: Projeler: zengin hücreler ve kapalı satırlar
Bir ürünün projeleri: her hücre düz yazıdan fazlasıdır. Proje kolonunda harfli bir karo, ad ve eş aralıklı paket adı; platformlar renkli noktalarla; örnekleme ve saklama birer etiketle; tarihin altında yaşı durur. Hücreye herhangi bir görünüm konur: `PantrixDataTableColumn`'un `cell`'i bir görünüm kurucusudur.

Başlıklar küçük, aralıklı büyük harflerdir: yazı stili `headerTextStyle` ile verilir, başlıkların kendisi büyük harfle yazılır (tablo bir başlığı kendiliğinden büyük harfe çevirmez: "ı" ile "i" her dilde aynı büyümez). Başlığın arkasındaki şerit `PantrixDataTableColors`'ın `headerContainer`'ıdır.

Pasif iki proje kapalıdır (`rowEnabled`): satırın gösterdiği her şey soluk çizilir. API anahtarı olmayan projede sayının yanında bir uyarı işareti durur; rengin söylediğini adı da söyler.

Dar bir yerde tablo kayıtların listesine döner ve her proje `listContent` ile verilen kartla çizilir: üstte ad ve durum, altında platformlar ve anahtarlar, en altta etiketler ve tarih.

## DataTableCrashGroups: Çökme grupları: sıralama ve satırın ayrıntısı
Bir uygulamanın çökme grupları: çok görülen en üstte. Sayı, kullanıcı ve son görülme kolonları sıralanır; başlıktaki ok büyükten küçüğe aşağıyı, küçükten büyüğe yukarıyı gösterir. En büyük sayı ve en çok kullanıcı kalın yazılır.

Satırın sonundaki oka bas: çökmenin ayrıntısı satırın altında, tablonun genişliğinde açılır. Ok satırın sonunda durur, kolonlar yana kaysa da yerinde kalır; başında durması istenirse stil söyler (`PantrixDataTableStyle(expander: .start)`). Ayrıntıda yığın izi eş aralıklı bir blokta, yanında ileti ve çökmenin en çok görüldüğü cihazlar vardır; geniş yerde yan yana, dar yerde alt alta dizilirler.

Tablonun üstündeki başlık ve "kaç gruptan kaçı" yazısı araç çubuğundadır (`toolbar`). Dar bir yerde her grup bir karttır: istisnanın adı ve yeri, altında önem ve durum etiketleri, en altta sayılar.

## DataTableRequests: İstekler: tablo ya da kartlar
Yakalanan ağ istekleri. Durum kodu rengiyle, yöntem bir etiketle, adres eş aralıklı yazıyla durur; uzun adresin başı ve sonu görünür, ortası kesilir. Süre kolonunda değerin yanında bir çubuk vardır: yavaş istek turuncu, hata dönen istek kırmızıdır, ve yavaş olanın adresinin yanında "YAVAŞ" yazar.

Araç çubuğundaki "Tablo" ve "Kartlar" düğmeleri düzeni seçer (`layout`): tablo her genişlikte tablodur ve sığmayınca yana kayar; kartlar her genişlikte kayıtların listesidir. Dar bir pencerede örnek kartlarla açılır.

Kartlarda her isteği `listContent` çizer: üstte durum kodu, yöntem ve sonuç; altında adres; onun altında boyut, ağ ve zaman, sonda süre; en altta kaydın genişliğinde süre çubuğu. Kayıtların çerçevesi, aralarındaki çizgi, sondaki ok ve açılan ayrıntı tablonundur: iki düzen aynı `rowDetail`'i gösterir, ve birinde açılan istek ötekinde de açıktır.

İstekler duruma, süreye, boyuta ve zamana göre sıralanır: başlığa basınca o kolona göre dizilirler, bir daha basınca sıra ters döner, üçüncüsünde kalkar. Kartlarda başlık yoktur; sıralayan kolonların adları kayıtların üstündeki şeritte durur ve aynı düğmelerdir. Bunu tablo yapar, örnek yalnızca `sort` bağını ve kolonların `comparator`'ını verir. Her kolon hücresindeki yazıyla değil arkasındaki sayıyla karşılaştırır: yazı olarak "412 KB", "84 KB"den önce gelirdi. Örnek en yeni istek üstte açılır.

Şeritte ok yalnızca sıralı kolonun adının yanında durur. Adlar sığmazsa şerit yana kayar, taştığı uca doğru solar ve sıralı olanın adı görünür yere gelir. Kaynak kolonu da sıralar, ama yalnızca tabloda: kartlar kaynağı göstermez, ve `showInList: false` ile adı şeritte durmaz.

Satırın ya da kaydın sonundaki ok isteğin tanımlayıcılarını ve adresin tamamını açar; adres seçilip kopyalanabilir. Bir istek açılınca açık olan kapanır: `expansion: .single` ile aynı anda tek satır açık durur. Söylenmezse tablo açılan her satırı açık tutar.
