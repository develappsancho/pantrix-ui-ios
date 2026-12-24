Yazısı görünür kalmak için küçülen metin alanı: bir tutar, bir kart numarası, kısa bir not; bütünü okunan her şey. Yazı kutuya sığdığı sürece stilinin boyutundadır; sığmayınca sığacak kadar küçülür, silindikçe yeniden büyür. Kutu yazıyla birlikte genişlemez.

Etiketi, kutusu ve yardım metni `PantrixTextField`'ınkilerdir ve onun `style` ile `colors`'ını alır. Metnine bir bağ alır; bir formun alanını alan bir başlatıcısı daha vardır.

- **Değişmeyen kutu.** Kutu bulunduğu yer kadar ya da kendisine verilen çerçeve kadar geniştir; uzayan yazı onu genişletmez, sığacak kadar küçülür.
- **En büyük boyut.** `textStyle` yazının en büyük hâlinin stilidir: temanın bir yazı rolü, bir tutar için `headline` gibi. Verilmezse `body`'dir. Stiline göre kısa kalan kutu, o stilin bir satırını alacak kadar uzar.
- **En küçük boyut.** `minFontSize` yazının inebileceği en küçük boyuttur, punto olarak: verilmezse temanın `footnote` boyutu. Dynamic Type iki boyutu da büyütür. En küçük boyutunda da sığmayan yazı her alandaki gibi kayar.
- **Birkaç satır.** `singleLine: false` ile yazı satırlara bölünür ve kutu `minLines`'tan `maxLines`'a kadar onunla uzar. Oradan sonra kutunun boyu değişmez, yazı satır aralığıyla birlikte küçülür.
- **Sabit yükseklik.** `minLines` ile `maxLines` aynıysa kutu, içinde ne olursa olsun aynı boydadır ve yazı o yüksekliğe sığdırılır. `maxLines` verilmezse kutu yazısıyla birlikte uzar ve hiçbir şey küçülmez.
- **Sığdırılan, gösterilen yazıdır.** `outputTransformation`'ın yalnızca gösterirken eklediği binlik ayırıcılar da hesaba girer. Yer tutucu yazının stilindedir ve uzunsa o da küçülür.
- **Küçülen, yazının boyutudur.** Hiçbir şey olduğundan küçük çizilmez: imleç, seçim ve tutamaçları yazının o anki boyutundadır.
- **İki başlatıcı.** `text` alan, yazılanı bir `String`'e olan bağa yazar. `field` alan bir formun alanına bağlanır.
- **Metin alanından gelenler.** `label`, `placeholder`, `supportingText`, `error`, ikonlar, `showClearButton`, `maxLength` ve dönüşümler metin alanındaki gibidir; SwiftUI'ın klavye için olan kendi değiştiricileri de öyle.
- **Otomasyon.** `tagKey` ile alan `AutoResizeTextField_<tagKey>`, temizleme düğmesi `AutoResizeTextFieldClear_<tagKey>` adını alır. Alan odağı aldığını ve temizlendiğini bildirir, metnini asla.

## AutoResizeTextFieldPlain: En yalın hâli
En az yazılan: bir `String`'e bir bağ ve bir etiket. Bir alan bulunduğu yer kadar geniştir; bu, SwiftUI'ın `frame`'iyle 280 puntoda tutuldu ve yazıyla birlikte genişlemez. Adres o kutuya sığmayacak kadar uzun, bu yüzden küçülmüş olarak çizilir.

Yazmaya devam et: yazı en küçük boyutuna, temanın `footnote` boyutuna kadar küçülür; orada küçülmeyi bırakır ve her alandaki gibi kayar. Sil: yazı yeniden büyür, ama stilinin boyutunu, burada `body`'yi, geçmez.

## AutoResizeTextFieldAmount: Büyük yazılan bir tutar
Bir havale tutarı, temanın en büyük stilinde: `textStyle: theme.typography.display`. Birkaç rakam kutuyu doldurur; sonrakilerle rakamlar kutuya sığacak kadar küçülür, kutunun eni de boyu da aynı kalır. Kutu, bu stilin bir satırını alacak kadar uzundur.

Klavyesi ondalık klavyedir, tutarın parçası olmayanı bir giriş dönüşümü dışarıda bırakır, binlik noktaları da bir çıkış dönüşümü yalnızca gösterirken koyar. Sığdırılan, çizilen yazıdır: noktalar da hesaba girer.

Metin kullanılacağı anda okunur: düğmeye basılınca `amount`. Okunan, yazılan metindir; gösterimde eklenen noktalar onun parçası değildir.

## AutoResizeTextFieldSmallestSize: En küçük boyut
Üç alan da `title` stilinde aynı adresi, 280 puntoda tutulan kutularda gösterir. Adres hiçbirine sığmaz, bu yüzden her biri kendi en küçük boyutuna inmiştir. İlkinde `minFontSize` verilmedi: yazı temanın `footnote` boyutuna kadar küçülür. İkincide en küçük boyut 14 puntodur. Üçüncüde stilden hesaplandı: stilin kendi boyutunun onda sekizi.

En küçük boyutunda da sığmayan yazı küçülmeyi bırakır ve her alandaki gibi kayar. Stilin kendi boyutunda ya da üstünde bir `minFontSize` yazıyı hiç küçültmez.

## AutoResizeTextFieldCardNumber: Kendi bağı olan alan
On altı rakamlı bir kart numarası. Bağ burada `Binding(get:set:)` ile kuruldu ve son sözü o söyler: bütünü rakam olan değişikliği tutar, olmayanı bütünüyle geri çevirir, alan da onu göstermez. Yardım metni çağıranın tuttuğu `String`'ten üretilir.

Yazı `title` stilindedir ve sığmadığı kutuda küçülür. En küçük boyutu etiket boyutudur (`minFontSize: theme.typography.label.size`): numara ondan küçük yazılmaz. Yer tutucu da yazının stilindedir.

## AutoResizeTextFieldIbanForm: Forma bağlı bir IBAN
`field` alan başlatıcı değerini, hatasını ve adını formdaki alanından alır: IBAN eksik bırakılıp çıkılırsa kuralın mesajı yardım metninin yerine geçer. `form` verilen alanda klavyenin return tuşu formu "IBAN'ı kaydet" düğmesi üzerinden gönderir. Forma bağlı bir alanın metni formdaki alanın değeridir: ayrıca tutulması gerekmez.

Yirmi altı karakter `callout` stilinde dar bir kutuya sığmaz: yazı küçülür ve IBAN'ın bütünü görünür kalır.

## AutoResizeTextFieldCourierNote: Birkaç satırlık bir not
`singleLine: false`, `minLines: 2` ve `maxLines: 4` ile yazı satırlara bölünür: kutu iki satır boyundadır ve yazıyla birlikte dört satıra kadar büyür. Not dört satırı geçince kutu aynı kalır, yazı satır aralığıyla birlikte sığacak kadar küçülür. Return tuşu yeni satır açar.

Metin kullanılacağı anda okunur: düğmeye basılınca `note`.

## AutoResizeTextFieldCardMessage: Yüksekliği sabit alan
Bir hediye kartına yazılan mesaj, yüksekliği sabit bir alanda: `minLines` da `maxLines` da dörttür ve kutu mesaj kısayken de aynı boydadır. Yazı `title` stilinde başlar; kutuya sığmayınca bütünü görünecek en büyük boyuta iner, silindikçe yeniden büyür.

Yükseklik, en büyük hâlindeki yazının dört satırınınkidir. Küçülen yazının o yükseklikte dörtten çok satırı olur.

## AutoResizeTextFieldSupportingTextAndError: Yardım metni ve hata
`supportingText` kutunun altında durur. `error: true` kenarlığı, etiketi, yardım metnini ve imleci `danger` rolüne çevirir ve VoiceOver mesajı alanın adıyla birlikte okur. Alan hatada başlar: 75.000, günlük limitin üstünde. Bir rakam sil: hata kalkar.

Hatayı alan değil çağıran hesaplar; burada `amount`'u okuyarak. Okunan, yazılan rakamlardır: binlik noktaları yalnızca çizilir.

## AutoResizeTextFieldReadOnlyAndDisabled: Salt okunur ve devre dışı
`readOnly: true` verilen alana yazılamaz, ama metni seçilip kopyalanabilir: basılı tut. Bakiye `headline` stilindedir ve binlik noktalarıyla gösterilir; sığmadığı kutuda, yazılabilen bir alandaki gibi küçülür.

SwiftUI'ın kendi `.disabled(true)`'su verilen alan temanın devre dışı renkleriyle çizilir ve odak almaz. Yazısı yine kutusuna sığdırılır.

## AutoResizeTextFieldOwnColorsAndStyle: Kendi renkleri ve stili
Bu alanın kendi stili ve renkleri yoktur: `PantrixTextField`'ın `PantrixTextFieldColors`'ını ve `PantrixTextFieldStyle`'ını alır. Metin alanlarını yeniden biçimleyen bir ürün bunu da biçimlemiş olur.

İlk alanda yazı, odaktaki kenarlık ve imleç uygulamanın kendi morudur. İkincinin kutusu tam yuvarlaktır: `PantrixTextFieldStyle(shape: .full)`. `textStyle` ile `style` ayrı şeylerdir: ilki yazının, ikincisi kutunun stilidir.
