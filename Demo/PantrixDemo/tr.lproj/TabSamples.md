Aynı içeriğin görünümleri arasında geçen bir sekme satırı: biri seçilidir ve bir işaret, bir sonraki seçilene kayar.

Sekmeler yalnızca satırdır; seçilen görünümü uygulama, satırın altında kendisi çizer. Hangi sekmenin seçili olduğu da ekranın durumudur: satıra sırasının bağı verilir (`selectedIndex`), kullanıcının seçtiği oraya yazılır. Satır kendisi bir şey saklamaz.

- **İşaret.** Seçili sekmeyi stilin `indicator`'ı işaretler: altında bir çizgi, üstünde bir çizgi, arkasında bir hap ya da yalnızca rengi. İşaret seçim değişince kayar; hareketin azaltıldığı temada yerine hemen geçer.
- **Paylaşılan ya da kayan satır.** Sekmeler satırın genişliğini paylaşır. `scrollable` ile her biri etiketi kadar geniştir ve satır yana kayar: seçili sekmede açılır, sonra seçileni ortasına getirir.
- **İkon ve rozet.** `PantrixTabItem(icon:)` etiketin önünde, `badge` arkasında durur: bir sayı ya da bir nokta. Sekme dar kaldığında kısaltılan etikettir, rozet bütün kalır. Rozet 99'u aşan sayıyı "99+" diye yazar; `PantrixItemBadge(maxCount:)` bu sınırı yükseltir, `compact` sayıyı temanın dilinde binlerle kısaltır.
- **Devre dışı sekme.** `enabled: false` verilen sekmeye basmak bir şey yapmaz, ok tuşları onu atlar ve hangi renk verilirse verilsin temanın devre dışı yazı rengiyle çizilir.
- **Klavye.** Tam Klavye Erişimi'nde, odak bir sekmedeyken ok tuşları sonraki ya da önceki sekmeyi seçer ve odağı da taşır; sondan başa döner, sağdan sola düzende ters yönde gider. Home ve End ilk ve son sekmeyi seçer, Delete `onClose` verilen sekmeyi kapatır.
- **VoiceOver.** Satır bir sekme çubuğu olarak okunur ve her sekme seçili olup olmadığını söyler. Rozetin açıklaması etiketten sonra, sekmenin parçası olarak okunur.
- **Boyut.** Bir sekme 44 punto, bir parmağa gereken kadar yüksektir ve stile hangi `height` verilirse verilsin bundan alçak olmaz; Dynamic Type yazıyı büyütünce etiketiyle birlikte uzar.
- **Renk.** Satırın kendi dolgusu yoktur: sayfanın ya da bir yüzeyin üstünde durur. `PantrixTabsColors` seçili ve seçili olmayan sekmelerin, işaretin ve alttaki ince çizginin rengini verir.
- **Kapatılan sekme.** `onClose` verilen sekmenin sonunda bir çarpı durur ve sekme VoiceOver'a "Kapat" eylemini sunar. `trailing` son sekmenin hemen ardına bir düğme koyar: yeni bir sekme açan "+".
- **Otomasyon.** `tagKey` ile satır `Tabs_<tagKey>`, sekmeleri `Tabs_<tagKey>.Tab_<key>` olur. Bir seçim, sekmenin sırasıyla ve basışla mı tuşla mı yapıldığıyla bildirilir; etiketiyle hiçbir zaman.

## TabsPlain: Bir profilin görünümleri
En yalın hâli: satırın genişliğini eşit paylaşan üç sekme ve altında seçilen görünüm. Seçili sekmenin sırası ekranın durumudur: ekranın kendi `@State`'i, satıra bağı verilir.

Görünümü sekmeler çizmez: altındaki metin burada, `switch` ile seçilir. Varsayılan işaret seçili sekmenin altındaki çizgidir.

## TabsBadges: Rozetli sekmeler
`badge` etiketin arkasına bir `PantrixItemBadge` koyar: `count` verilirse bir sayı, verilmezse bir nokta. "İşlemler" sekmesi görülmemiş işlemlerin sayısını gösterir; sekme açılınca sayı sıfırlanır ve rozet kalkar. "Ayarlar"daki nokta bekleyen bir güncellemeyi söyler.

VoiceOver rozetin `accessibilityLabel`'ını sekmenin adından sonra okur: "İşlemler, 3 yeni işlem". Tek başına bir sayı neyi saydığını söylemez; bu yüzden açıklamanın varsayılanı yoktur, nil vermek bir karardır.

## TabsIndicators: Seçili sekmenin işareti
Seçili sekmeyi neyin işaretlediğini stil söyler: `PantrixTabsStyle(indicator:)`. Dört satır aynı seçimi gösterir ve her birinin üstünde işaretinin adı yazar; birinde başka bir sekmeye bas, dördü birlikte değişir.

`underline` varsayılandır: seçili sekmenin alt kenarında bir çizgi. `top` aynı çizgiyi üst kenara koyar, değiştirdiği içeriğin altında duran bir satır için. `pill` seçili sekmenin arkasına `primary` rolünün soluk dolgusunda bir hap koyar ve satırın altındaki ince çizgiyi çizmez: iOS'taki bölümlü denetimin çizimidir, burada bir grafiğin dönemini seçer. `none` işaret çizmez; seçili sekmeyi yalnızca rengi söyler.

Stilin yazıldığı yerde sonuncusu tam yazılır, `PantrixTabIndicator.none`: orada yalın bir `.none` Swift'in nil'idir ve işareti temaya bırakır.

## TabsScrollable: Yana kayan, ikonlu kategoriler
Satıra sığmayacak kadar çok kategori, her biri ikonuyla. `scrollable: true` ile her sekme etiketi kadar geniştir ve satır yana kayar. Seçilen sekme satırın ortasına gelir, böylece iki yanındaki sekmeler de görünür ve basılır.

"Gelen kutusu"ndaki sayı yazılan en büyük sayıyı aşar: "99+". "Yıldızlı"nın rozeti `maxCount: 999` ile yüzlerce iletiyi tam yazar: "142". "Günlük"ün rozeti `compact: true` ile sayıyı bir kartın rakamı gibi binlerle kısaltır, temanın dilinde: İngilizcede "884.4K", Türkçede "884,4 B". Son kategori devre dışıdır: basılamaz ve ok tuşları onu atlar.

## TabsWithAPager: Kaydırılan sayfalarla birlikte
Seçimi kullanıcı kadar uygulama da değiştirir. Burada seçili sekme, bütün sayfalarla dönen bir `ScrollView`'un (`scrollTargetBehavior(.paging)`) sayfasıdır: sayfayı yana kaydır, işaret yeni sekmeye kayar. Bir sekmeye basıldığında sekmeler yalnızca basılanı bağa yazar; sayfayı çeviren bağın `set`'idir.

## TabsNoSelection: Seçili sekme olmadan
`selectedIndex` sekmelerin dışında bir sıra olduğunda hiçbir sekme seçili değildir ve işaret çizilmez: uygulama, sekmelerden hiçbirinin görünümü olmayan bir yerdedir. Düğmeye bas: seçim kalkar. Bir sekmeye bas: geri gelir.

## TabsOwnColors: Kendi renkleriyle
`colors` satıra temanın değil, verilen renkleri verir. İlk satıra seçili sekmenin ve çizginin rengi verildi; seçili olmayanlar ve alttaki ince çizgi temanın renginde kalır. "Bekliyor" sekmesinin rozeti de tonunun değil, kendisine verilen rengin dolgusuyla çizilir.

İkinci satır bir hap satırı ve yalnızca hapın dolgusu verildi. O dolgu temanın bir rolünün rengi olduğu için seçili etiketin rengini tema eşleştirir. Hiçbir rolde olmayan bir dolguda `selectedContent` de verilir.

## TabsClosable: Kapatılan sekmeler ve sonlarında bir düğme
Belgelerin sekmeleri: her biri `onClose` ile kapatılır, son sekmenin ardındaki "+" (`trailing`) yeni bir belge açar ve onu seçer. Çarpı ayrıca okunmaz: VoiceOver "Kapat"ı sekmenin kendi eylemleri arasında bulur. Tek kalan sekmenin çarpısı yoktur. Satırın altında ince çizgi yok: `PantrixTabsStyle(dividerWidth: 0)`.

Kaydedilmemiş bir belgenin (`unsaved`) çarpısının yerinde bir nokta durur ve noktaya basmak sekmeyi kapatır; VoiceOver sekmenin adından sonra "Kaydedilmedi" der. "Belge 2" ve yeni açılanlar kaydedilmemiştir.

## TabsUnderlinedLabels: Etiket kadar alt çizgi
Alt çizgi yalnızca etiket kadar (`PantrixTabsStyle(indicatorWidth: .content)`): sekmenin iç boşluğu çizginin dışında kalır. Etiketler stilin yazısıyla yazılır (`labelRole`), seçili olan kalın (`selectedLabelWeight`), ötekiler yarı kalın (`labelWeight`). Sekmelerin iç boşluğu yok, aralarında `gap` kadar boşluk var: ilk etiket satırın kenarından başlar, etiketler 18 punto aralıklı durur.

## TabsWithSlots: Etiketin yanında bir söz
Bir sekme etiketinin yanında kendi içeriğini taşıyabilir: `trailing` etiketin ardından, `leading` ikonun yerinde durur. İçindeki yazı ve ikon, kendi rengi yoksa sekmenin durumunun rengini alır. Burada bir sekmenin yeni olduğunu küçük bir `PantrixTag` söyler, ötekinin başında durumunu gösteren bir nokta var. VoiceOver etiketten sonra yuvadaki sözü de okur.
