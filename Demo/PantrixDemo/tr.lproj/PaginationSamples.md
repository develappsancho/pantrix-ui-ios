Uzun bir listenin ya da bir tablonun sayfaları arasında gezdiren satır: önceki, numaralarıyla sayfalar ve sonraki. Bir arama sonucunun, bir sipariş tablosunun ya da bir arşivin altında durur.

Hangi sayfanın ekranda olduğu ekranın durumudur: satıra ekrandaki sayfanın numarasının bağı (`page`, birden sayılır) ve kaç sayfa olduğu (`pageCount`) verilir; bir sayfa istenince numarası bağa yazılır. Satır kendisi bir şey saklamaz: `page` hangi sayfayı söylüyorsa onu gösterir.

Numaralar satıra sığdıkça durur. Onlara dar gelen bir yerde satır önce daha az numara gösterir; numaralı hiçbir satırın sığmadığı yerde, dik tutulan bir telefonda ya da bir tablonun dar ayağında, önceki, "Sayfa 3 / 10" ve sonraki olarak dizilir; yeri olduğunda yeniden numaralarıyla.

Bir tablonun ayağında iki yardımcısı yanında durur: `PantrixPageSize` bir sayfada kaç satır gösterileceğini seçtirir, `PantrixPageJump` numarası yazılan sayfaya götürür.

- **Numaralar ve boşluklar.** İlk ve son `boundaryCount` sayfa ile ekrandaki sayfanın iki yanındaki `siblingCount` sayfa gösterilir; aradakiler üç noktalı bir boşluğa katlanır. İkisi de verilmezse birdir. Bir boşluk en az iki sayfanın yerini tutar: arada tek sayfa kaldıysa o sayfanın kendisi gösterilir. Katlanacak kadar sayfa olduğunda satırda, hangi sayfa ekranda olursa olsun, aynı sayıda öğe vardır: bir uca yakınken o yanda daha çok sayfa durur.
- **Dar yerde.** Numaralarına dar gelen satır adım adım katlanır: önce ekrandaki sayfanın yanında daha az sayfa gösterir, sığdığı kadarını; o da sığmazsa uçlarda daha az sayfa, bire kadar. Numaralı hiçbir satırın sığmadığı yerde önceki, "Sayfa 3 / 10" ve sonraki olarak dizilir. Yer, satırın en geniş olduğu sayfa için sorulur: satır her sayfada aynı katlanır ve sayfa değiştikçe düzeni değişmez. Nasıl dizileceğini pencere değil, satıra kalan genişlik belirler. `PantrixPaginationLayout.compact` kısa satırı her genişlikte ister. Düğmelerinden de dar bir yerde kısa satır küçültülerek çizilir, kesilmez.
- **İlk ve son sayfa.** `firstAndLast: true` öncekinin ve sonrakinin dışına birer düğme daha koyar: biri ilk sayfaya, öteki son sayfaya gider. İlk sayfada baştaki iki düğme, son sayfada sondaki iki düğme basılmaz. Dört düğme numaralara kalan yeri azaltır.
- **Ekrandaki sayfa.** Dolgusuyla ayrılır ve düğme değildir: ona basmak bir şey yapmaz.
- **Uçlar.** İlk sayfada önceki, son sayfada sonraki basılmaz. Sayfaların dışında kalan bir `page` en yakın sayfa sayılır. Birin altındaki bir `pageCount` bir sayılır: içinde hiçbir şey olmayan listenin tek, boş bir sayfası vardır ve satırın okları basılmaz.
- **Basılmayan satır.** `.disabled(true)` satırın tamamını kapatır: hiçbir parçası basılmaz ve satır temanın devre dışı renkleriyle çizilir.
- **Klavye.** Tam Klavye Erişimi'nde numaraların ve okların her biri ayrı bir duraktır; onlara boşluk tuşu basar. Ekrandaki sayfa da bir duraktır: klavyeyle açılan sayfada odak yerinde kalır. Son ya da ilk sayfaya gelen bir oka artık basılamaz, odağını ekrandaki sayfaya verir; kısa satırda öteki yandaki oka.
- **Ölçüler.** `PantrixPaginationStyle.itemSize` bir numaranın, öncekinin ve sonrakinin boyudur: 36 punto. Ona sığmayan uzun bir numara öğesini genişletir; önceki ve sonrakinin ikonu öğenin yarısından 4 punto büyüktür. `itemShape` köşeleri verir, verilmezse tam yuvarlaktır. `itemGap` iki komşunun arasıdır ve yoğunlukla ölçeklenir. Her öğenin çevresinde bir parmağa gereken 44 punto ayrılır; satır öğeleri kadar geniş, en az o kadar yüksektir.
- **Yazı.** `textStyle` numaraların ve kısa satırın sözlerinin yazı stilidir, verilmezse temanın `label` stili. Stil öğeyi büyütünce yazı kendiliğinden büyümez: büyük öğeye büyük yazı da verilir.
- **Rakamlar.** Numaralar, kısa satırın sözlerindeki sayılar ve VoiceOver'ın söylediği adlardaki sayılar temanın dilinin rakamlarıyla yazılır: Arapça pakette Arap rakamlarıyla. `page` her dilde aynı sayıdır.
- **Renkler.** `PantrixPaginationColors` numaraları ve kısa satırın sözlerini (`content`), önceki, sonraki ve boşluk işaretlerini (`control`), ekrandaki sayfanın dolgusunu ve numarasını (`selectedContainer`, `selectedContent`) ayrı ayrı boyar. Bir dolgunun üstünde renk verilmeyen satırın tamamı dolgunun üstüne yazılan renktedir; ekrandaki sayfa, o rengin bir payı olan dolgusuyla ayrılır.
- **VoiceOver.** Bir numara, açtığı sayfayla adlandırılan bir düğmedir: "Sayfa 4". Ekrandaki sayfa düğme değildir: "Geçerli sayfa" değeriyle okunur. Boşluklar okunmaz. İlk ve son sayfaya giden düğmelerin adı "İlk sayfa" ve "Son sayfa"dır. Satır "Sayfalama" adlı bir gruptur.
- **Sağdan sola.** Sağdan sola okunan dillerde satır sağdan başlar ve oklar döner.
- **Sayfa boyu.** `PantrixPageSize` "Sayfa başına" sözleri ve yanında boyların select'idir. Seçilen boy çağıranındır: `pageSize` onun bağıdır, başka bir boy seçilince oraya yazılır; seçili boyu yeniden seçmek bir şey yazmaz. Boylar verilmezse 10, 25, 50 ve 100'dür (`PantrixPageSize.defaultPageSizes`); `pageSizes` başkalarını verir. Boylardan biri olmayan bir `pageSize` da seçili gösterilir ve listede, kendisinden büyük ilk boyun önünde durur. Select en uzun boyun gerektirdiği kadar geniştir: seçim değiştikçe satır yerinde durur.
- **Sayfaya git.** `PantrixPageJump` "Sayfaya git" sözleri ve yanında kısa bir alandır. Return tuşu yazılan sayfayı `onPageChange` ile bildirir ve alanı boşaltır; odak alanda kalır, sonraki numara yeniden basmadan yazılır. Sayfaların dışında kalan bir numara en yakın sayfa sayılır; boş alan bir şey bildirmez. Alan yalnızca rakam alır, hangi yazının olursa olsun, ve son sayfanın numarasındaki kadar hane tutar.
- **Yardımcıların sözleri.** İkisinde de sözler kontrolün önünde, satırın başladığı yandadır ve göz içindir: VoiceOver'a, adı o sözler olan tek bir kontrol verilir. `label` sözleri değiştirir. Dar yerde sözler kısalır, kontrol kısalmaz. `.disabled(true)` sözleri devre dışı yazı rengiyle yazar ve kontrolü kapatır.
- **Otomasyon.** `tagKey` verilen satır `Pagination_<tagKey>` olur ve parçaları onun içinde adlandırılır: `Pagination_orders.Page_4`, `Pagination_orders.Step_previous`, `Pagination_orders.Step_next`, `Pagination_orders.Step_first`, `Pagination_orders.Step_last`, kısa satırın sözleri `Pagination_orders.Text_position`. İstenen her sayfa, numarasıyla ve onu neyin istediğiyle (`page`, `previous`, `next`, `first`, `last`), `select` olarak bildirilir. Yardımcılar `PageSize_<tagKey>` ve `PageJump_<tagKey>` olur; içlerindeki select `Select_<tagKey>_page_size`, alan `TextField_<tagKey>_page_jump` etiketini taşır.

## PaginationPlain: Sayfalar arasında gezinme
En yalın hâli: ekrandaki sayfanın bağı (`page`) ve kaç sayfa olduğu (`pageCount`). Hangi sayfada olunduğu ekranın durumudur; satır onu tutmaz: istenen sayfanın numarasını bağa yazar ve bağın söylediği sayfayı gösterir. Sayfa değişince ne olacağı `onChange(of:)` ile söylenir.

Bir numaraya ya da iki uçtaki oklara bas: istenen sayfa kartın "Son olay" satırına yazılır. Ekrandaki sayfa dolguludur ve düğme değildir: ona basmak bir şey yapmaz. İlk sayfada önceki, son sayfada sonraki basılmaz.

On sayfa var: satır ilk ve son sayfayı, ekrandakini ve iki yanındakileri gösterir, aradakileri üç noktalı bir boşluğa katlar. Dik tutulan bir telefonda bu kadarı sığmaz. Satır orada, telefonun genişliğine göre, ya daha az numara gösterir ya da kısa hâlindedir: önceki, "Sayfa 1 / 10" ve sonraki.

## PaginationOrders: Sayfa sayfa gösterilen bir liste
Kırk sekiz siparişlik bir liste, sayfada beş sipariş: on sayfa eder ve sonuncusunda üç sipariş kalır. Sayfa sayısı listenin kendisinden hesaplanır. Satır yalnızca hangi sayfanın istendiğini söyler; o sayfanın siparişlerini göstermek ekranın işidir.

Sonrakine bas, numaraların sığdığı yerde bir numaraya da basabilirsin: liste o sayfanın siparişlerine geçer ve altındaki yazı kaçıncı siparişlerin göründüğünü söyler. Son sayfaya git: orada üç sipariş vardır ve sonraki basılmaz.

Liste her sayfada beş sipariş yüksekliğindedir: son sayfada siparişi olmayan iki satır boş durur. Liste kısalsaydı altındaki satır yukarı kayar, basan parmağın altından çıkardı.

## PaginationSiblings: Ekrandaki sayfanın yanında ve uçlarda kaç sayfa
`siblingCount` ekrandaki sayfanın iki yanında, `boundaryCount` satırın iki ucunda kaç sayfanın gösterileceğini söyler; ikisi de verilmezse birdir. Yirmi sayfalık dört satır aynı sayfayı gösterir: birinde bir sayfaya basınca dördü de oraya gider.

İlk satıra ikisi de verilmedi. İkincisi ekrandaki sayfanın iki yanında ikişer, üçüncüsü iki uçta ikişer sayfa gösterir. Sonuncusunda ikisi de sıfırdır: ortada yalnızca ekrandaki sayfa kalır ve ötekilere oklarla gidilir.

Bir satırda, hangi sayfa ekranda olursa olsun, aynı sayıda öğe vardır. İlk satırda 1'e bas: bir uca gelince boşluklardan biri kalkar ve yerini o uçtaki sayfalar alır; son satırda ilk sayfanın yanında ikincisi de durur.

Satırlar yana kayan bir `ScrollView`'dadır: orada genişliğin sonu yoktur ve satırlar dar bir ekranda da numaralarıyla durur.

## PaginationFirstLast: İlk ve son sayfaya giden düğmelerle
`firstAndLast: true` öncekinin ve sonrakinin dışına birer düğme daha koyar: biri ilk sayfaya, öteki son sayfaya gider. Sayfası çok olan bir listede, bir arşivde, bir ucundan ötekine tek basışla gitmek içindir.

Son sayfa düğmesine bas: satır kırkıncı sayfaya gider; orada sonraki de son sayfa düğmesi de basılmaz. İlk sayfa düğmesi birinci sayfaya götürür ve orada baştaki iki düğme basılmaz. İstenen sayfa kartın "Son olay" satırına yazılır.

Dört düğme numaralara kalan yeri azaltır: bu satır, aynı genişlikte, iki düğmeli olandan önce katlanır. Dik tutulan bir telefonda kısa hâlindedir: iki düğme, "Sayfa 12 / 40" ve iki düğme. Dört düğmenin yanında sözlere yer kalmayan yerde, örneğin Dynamic Type'ın büyük bir boyunda, sözlerin sonu kesilir, düğmeler kesilmez.

## PaginationNarrow: Numaralara dar gelen yerde
Aynı satır üç genişlikte: ilki örneğin genişliğinde, ikincisi en çok 360 puntoluk, üçüncüsü 240 puntoluk bir çerçevede. Satır yerine adım adım uyar. Örneğin yeterince geniş olduğu yerde, bir iPad'deki gibi, ilk satır on sayfanın yedi öğesini de gösterir; ikinci çerçeve onlara dar gelir: satır orada ekrandaki sayfanın yanlarındaki sayfalardan vazgeçer ve beş öğeyle durur. Üçüncü çerçeveye o da sığmaz: satır önceki, "Sayfa 3 / 10" ve sonraki olarak dizilir. Bunun için hiçbir şey verilmedi: satır pencereye değil, kendisine kalan genişliğe bakar.

Üçü aynı sayfayı gösterir: çerçevelerden birindeki sonrakine bas, üçü de o sayfaya gider. Bir satır her sayfada aynı katlanır: sayfa değiştikçe hiçbirinin düzeni değişmez. Bir iPad'de pencereyi daralt: üstteki satır da önce daha az numara gösterir, sonra kısa hâline geçer.

Dik tutulan bir telefonda üstteki satır, telefonun genişliğine göre, zaten daha az numara gösterir ya da kısadır. İkinci çerçeve orada örnekten geniş değildir ve satırı kısa hâline üsttekinden önce geçer.

## PaginationCompact: Her genişlikte kısa satır
`PantrixPaginationStyle(layout: .compact)` kısa satırı her genişlikte ister: numaraların sığacağı yerde de satır önceki, sayfanın yeri ve sonrakidir. Bir numaraya atlanmayan, sayfadan sayfaya ilerlenen yerde, bir tablonun ayağında kullanılır.

Sonrakine bas: sözler "Sayfa 2 / 5" olur. Beşinci sayfada sonraki, ilk sayfada önceki basılmaz.

## PaginationDisabled: Liste yüklenirken basılmayan satır
`.disabled(true)` satırın tamamını kapatır: numaralar, önceki ve sonraki basılmaz ve satır temanın devre dışı renkleriyle çizilir. Bir sayfa yüklenirken ikinci bir sayfa istenmesin diye kullanılır: `.disabled(isLoading)`.

Anahtar açıkken liste yükleniyor sayılır: sonrakine ya da, numaraların sığdığı yerde, bir numaraya bas; kartın "Son olay" satırı değişmez. Anahtarı kapat ve yeniden bas: istenen sayfa bildirilir. Ekrandaki sayfa basılmayan satırda da bellidir: numaralı satırda dolgusuyla, kısa satırda sözleriyle.

## PaginationFoot: Bir tablonun ayağında: sayfa boyu ve sayfaya git
Bir tablonun ayağı: `PantrixPageSize` bir sayfada kaç sipariş gösterileceğini seçtirir, `PantrixPagination` sayfalar arasında gezdirir, `PantrixPageJump` numarası yazılan sayfaya götürür. Üçü bir `FlowRow`'dadır: yeri olan yerde yan yana durur, dar yerde sığmayan alt satıra iner; dik tutulan bir telefonda üçü alt alta durur. Bir `HStack` hiçbirini alt satıra indirmez: tuttuklarını olan yere sıkıştırır. Üçünün yüksekliği aynı olmayabilir: `FlowRow` onları ortalarından hizalar.

Üçü de ekranın durumunu okur ve birbirini bilmez. Sayfa boyunu değiştir: kırk sekiz sipariş üçer üçer on altı, onar onar beş sayfa eder; satırın numaraları ve alanın aldığı hane sayısı yeni sayfa sayısına uyar. Boy değişirken görünen ilk sipariş ekranda kalır: açılan sayfa, o siparişin yeni boyda düştüğü sayfadır. Dördüncü sayfada, 16–20 arası görünürken 10'u seç: ikinci sayfa, 11–20 arası gelir. Kırk sekiz sipariş için boylar küçük: hazır boyların (`PantrixPageSize.defaultPageSizes`) ilkinden, 10'dan önce 3 ve 5.

Alana bir numara yaz ve Return tuşuna bas: o sayfa açılır ve alan boşalır. Son sayfadan büyük bir numara son sayfayı açar; alan rakamdan başkasını almaz. İstenen sayfa, neyle istenirse istensin, kartın "Son olay" satırına yazılır.

## PaginationArabic: Arapçada: sağdan başlayan satır ve Arap rakamları
Arapça bir bölümde aynı satır: içteki temaya yalnızca `locale` verildi, `PantrixLocale.arabic`. Satır sağdan başlar: önceki sağdadır, oklar döner ve numaralar sola doğru büyür. Numaralar Arap rakamlarıyla yazılır: dilin paketi rakamlarını da taşır (`PantrixStrings.Words`'ün `digits`'i). Alttaki, kısa satırdır: sözleri Arapçadır ve sayıları aynı rakamlarla yazılır.

Bir sayfaya bas: kartın "Son olay" satırı istenen sayfayı uygulamanın dilinde yazar. Rakamlar yalnızca yazılışı değiştirir: `page` her dilde aynı sayıdır. VoiceOver'ın söylediği adlar da Arapçadır ve aynı rakamlarla yazılır.

Dik tutulan bir telefonda üstteki satır da, telefonun genişliğine göre, daha az numara gösterir ya da kısadır.

## PaginationOwnColors: Kendi renkleriyle ve bir dolgunun üstünde
`colors` numaraların ve kısa satırın sözlerinin (`content`), önceki, sonraki ve boşluk işaretlerinin (`control`), ekrandaki sayfanın dolgusunun ve numarasının (`selectedContainer`, `selectedContent`) rengini ayrı ayrı alır; verilmeyen temanınki kalır. İlk satırda oklar ve ekrandaki sayfanın dolgusu temanın hiçbir rolünde olmayan, uygulamanın kendi morundadır. Tema tanımadığı bir dolgunun üstünde neyin okunduğunu bilemez: numarasının rengi de verildi. Öteki numaralar verilmedi ve temanın yazı renginde kaldı.

İkinci satır temanın zemini olmayan bir dolgunun üstündedir ve hiçbir renk verilmedi: dolgu, üstüne ne renkle yazıldığını söyler ve satırın tamamı o renkle yazılır. Ekrandaki sayfa, aynı rengin bir payı olan dolgusuyla ayrılır.

## PaginationSizes: Ölçüler ve şekil
`style` satırın ölçülerini verir; yalnızca verilen alanlar değişir. `itemSize` bir numaranın, öncekinin ve sonrakinin boyu, `itemShape` köşeleri, `itemGap` iki komşunun arasıdır. Okların ikonu öğeyle birlikte büyür ve küçülür: öğenin yarısından 4 punto büyüktür.

Ortadaki satır hiçbir şey verilmemiş hâlidir. Üstteki 24 puntoluk, tam yuvarlak öğelerle ve aralarına boşluk konmadan kuruldu; alttaki 48 puntoluk öğelerle, orta köşelerle ve 8 punto aralıkla. Küçük öğelerin çevresinde de bir parmağa gereken 44 punto ayrılır: öğeler küçülür ama birbirine bundan fazla yaklaşmaz.

Öğe büyüyünce yazı kendiliğinden büyümez: alttaki satıra `textStyle` ile temanın `title` stili de verildi.
