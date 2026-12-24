Etiketi kutusunun içinde duran ve yazısı görünür kalmak için küçülen metin alanı: bir tutar, bir kart numarası, kısa bir not, dolgulu metin alanının kutusunda. Yazı kutuya sığdığı sürece stilinin boyutundadır; sığmayınca sığacak kadar küçülür, silindikçe yeniden büyür.

`PantrixAutoResizeTextField`'ın yaptığı her şeyi `PantrixFilledTextField`'ın kutusunda yapar. Dolgulu alanın `style` ve `colors`'ını alır: dolgulu alanlar birlikte biçimlenir. Metnine bir bağ alır; bir formun alanını alan bir başlatıcısı daha vardır.

- **Kutunun içindeki etiket.** `label` dinlenirken yazının yerinde durur: yazının stili ne olursa olsun `body` boyutunda. Odakta ya da bir metin varken yazının üstündeki satırına çıkar.
- **Değişmeyen kutu.** Kutu bulunduğu yer kadar ya da kendisine verilen çerçeve kadar geniştir; uzayan yazı onu genişletmez, sığacak kadar küçülür ve kısalınca yeniden büyür.
- **En büyük boyut.** `textStyle` yazının en büyük hâlinin stilidir: temanın bir yazı rolü, bir tutar için `title` gibi. Büyük bir stil kutuyu yalnızca etiketinin ve o stilin bir satırının sığacağı kadar uzatır.
- **En küçük boyut.** `minFontSize` yazının inebileceği en küçük boyuttur, punto olarak: verilmezse temanın `footnote` boyutu. O boyutta da sığmayan yazı her alandaki gibi kayar.
- **Birkaç satır.** `singleLine: false` ile kutu `minLines`'tan `maxLines`'a kadar yazıyla uzar; oradan sonra kutunun boyu değişmez, yazı satır aralığıyla birlikte küçülür.
- **Sabit yükseklik.** `minLines` ile `maxLines` aynıysa kutu, içinde ne olursa olsun aynı boydadır ve yazı o yüksekliğe sığdırılır.
- **Yer tutucu.** `placeholder` etiket yerinden çıkmışken, alan boş ve odaktayken görünür. Yazının stilindedir ve uzunsa o da küçülür.
- **Dolgu, çerçeve ve hata.** Kutu dinlenirken dolgulu ve çerçevesizdir; odakta ve hatada çerçevelenir. `error` etiketin rengini değiştirmez. Devre dışı alanın dolgusu yoktur.
- **İki başlatıcı.** `text` alan, yazılanı bir `String`'e olan bağa yazar. `field` alan bir formun alanına bağlanır.
- **Otomasyon.** `tagKey` ile alan `FilledAutoResizeTextField_<tagKey>`, temizleme düğmesi `FilledAutoResizeTextFieldClear_<tagKey>` adını alır. Alan odağı aldığını ve temizlendiğini bildirir, metnini asla.

## FilledAutoResizeTextFieldPlain: En yalın hâli
En az yazılan: bir `String`'e bir bağ ve bir etiket. Bir alan bulunduğu yer kadar geniştir; bu, SwiftUI'ın `frame`'iyle 280 puntoda tutuldu ve yazıyla birlikte genişlemez. Hesap adı o kutuya sığmayacak kadar uzun, bu yüzden küçülmüş olarak çizilir; alanda bir metin olduğu için etiket de yazının üstündeki satırındadır.

Metni sil: kalan yazı yeniden büyür. Alan boşalıp odaktan çıkınca etiket yazının yerine iner.

## FilledAutoResizeTextFieldTextStyle: Yazı stili ve kutunun boyu
`textStyle` yazının en büyük hâlinin stilidir; verilmezse yazı `body` boyutundadır. Büyük bir stil kutuyu yalnızca etiketinin ve o stilin bir satırının sığacağı kadar uzatır: ilk iki alanı karşılaştır.

Üçüncü alan boş ve `display` stilinde. Etiket, yazının stili ne olursa olsun, yazının yerinde `body` boyutunda durur. Alana bas: etiket yukarı çıkar ve yer tutucu yazının stilinde belirir.

## FilledAutoResizeTextFieldSmallestSize: En küçük boyut
İki alan da `title` stilinde aynı adı, 280 puntoda tutulan kutularda gösterir ve ad ikisine de sığmaz. İlkinde `minFontSize` verilmedi: yazı temanın `footnote` boyutuna kadar küçülür. İkincide 16 puntodan küçük yazılmaz. `minFontSize` alışılmış yazı boyutu içindir: Dynamic Type onu da ötekilerle birlikte büyütür.

En küçük boyutunda da sığmayan yazı küçülmeyi bırakır ve her alandaki gibi kayar.

## FilledAutoResizeTextFieldPayment: Bir modele yazılan tutar
Bir ödeme tutarı, `headline` stilinde. Metin uygulamanın bir modelinindir: alan onun özelliğine, `$payment.amount`'a bağlıdır ve her değişiklik yazıldığı anda modeldedir.

Akış iki yönlüdür: modelde yapılan bir değişiklik alanda görünür. Buradaki model örneğin `@State`'inde durur ve onunla birlikte gider; ekrandan uzun yaşayacak olanı ekranın dışında kurulur ve ona verilir.

Alttaki satır modelin tuttuğunu gösterir, düğme de ondan okur: bir tutar gelmeden basılamaz.

## FilledAutoResizeTextFieldCustomerNumber: Kendi bağı olan alan
On iki rakamlı bir müşteri numarası. Bağ burada `Binding(get:set:)` ile kuruldu ve son sözü o söyler: bütünü rakam olan değişikliği tutar, olmayanı bütünüyle geri çevirir, alan da onu göstermez. Yardım metni çağıranın tuttuğu `String`'ten üretilir.

Geri çevrilen bir değişiklikten sonra imleç metnin sonuna gider. Uygun olmayanın yalnızca dışarıda bırakılması yetiyorsa `inputTransformation` daha kısadır: bunu metin alana girmeden yapar ve imleç yerinde kalır.

## FilledAutoResizeTextFieldReferenceForm: Forma bağlı bir referans kodu
`field` alan başlatıcı değerini, hatasını ve adını formdaki alanından alır: kod boş bırakılıp çıkılırsa kuralın mesajı yardım metninin yerine geçer. `form` verilen alanda klavyenin return tuşu formu "Referansı kaydet" düğmesi üzerinden gönderir.

Forma bağlı bir alanın metni formdaki alanın değeridir: ayrıca tutulması gerekmez.

## FilledAutoResizeTextFieldDeliveryAddress: Birkaç satırlık bir adres
Birkaç satırlık bir teslimat adresi: `singleLine: false` ile alan satırlarını `minLines` ve `maxLines` ile alır. Kutu iki satır boyundadır ve üç satıra kadar büyür; adres üç satırı geçince kutu aynı kalır, yazı satır aralığıyla birlikte sığacak kadar küçülür.

Yardım metni çağıranın tuttuğu `String`'ten üretilir. Sınırı 240 karakterdir; sayacı `showCharacterCount: false` ile gizlenmiştir.

## FilledAutoResizeTextFieldSupportingTextAndError: Yardım metni ve hata
`supportingText` kutunun altında durur. `error: true` kutuyu `danger` rengiyle çerçeveler; yardım metni ve imleç de o renge döner ve VoiceOver mesajı alanın adıyla birlikte okur. Etiket kendi renginde kalır.

Alan hatada başlar: plakada küçük harfler var. Onları büyük harfle yeniden yaz: hata kalkar. Hatayı alan değil çağıran hesaplar; burada `plate`'i okuyarak.

## FilledAutoResizeTextFieldDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su alanın dolgusunu kaldırır: alan temanın devre dışı yazı rengiyle çizilir ve odak almaz. Yazısı yine kutusuna sığdırılır: IBAN `title` stilindedir ve sığmadığı kutuda küçülür.

`readOnly: true` ile alanın dolgusu yerindedir: metni basılı tutularak seçilir ve kopyalanır, yalnızca değiştirilemez.

## FilledAutoResizeTextFieldOwnColorsAndStyle: Kendi renkleri ve stili
Bu alan, dolgulu metin alanının `PantrixFilledTextFieldColors`'ını ve `PantrixFilledTextFieldStyle`'ını alır: dolgulu alanlar birlikte biçimlenir.

İlk alanın dolgusu, etiketi, yazısı, çerçevesi ve imleci uygulamanın kendi morundandır; odaktaki dolgu verilmedi, temanın yüzey rengidir. İkincinin kutusu tam yuvarlaktır: `PantrixFilledTextFieldStyle(shape: .full)`. `textStyle` yazının, `style` kutunun stilidir.
