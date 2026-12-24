Kullanıcının yazdığı metin: bir ad, bir e-posta adresi, birkaç satırlık bir not. Etiketi kutunun üstünde durur ve yerinden oynamaz: yer tutucuyu örtmez, yazarken de okunur. Kutunun altında yardım metni ya da hatanın mesajı, iki ucunda ikonlar, sonunda alanı boşaltan bir düğme ve altında bir karakter sayacı olabilir.

Alan sistemin kendi alanıdır: klavye, yazı imleci, seçim ve düzeltmeler iOS'undur. Klavyenin ne olduğunu ve return tuşunun ne yaptığını SwiftUI'ın kendi değiştiricileri söyler; alanın ardına yazılırlar: `keyboardType`, `textContentType`, `submitLabel` ve `onSubmit`.

- **İki başlatıcı.** `text` alan, yazılanı bir `String` bağına yazar; `selection`'ı neyin seçili olduğunu ve yazı imlecinin nerede durduğunu söyler, onu oynatan bir ekran için. `field` alan değerini, hatasını ve adını formdaki alanından alır.
- **Etiket ve yer tutucu.** `label` kutunun üstünde yazar ve alanın VoiceOver'daki adıdır; etikete basmak da yazı imlecini kutuya koyar. `placeholder` alan boşken görünür. Etiketi olmayan alanın adını `accessibilityLabel` söyler.
- **İsteğe bağlı alan.** `optional` etiketin sonuna temanın dilinde "İsteğe bağlı", `required` ise "Zorunlu" yazar; VoiceOver sözü etiketten sonra duyar. Etiketin yazısını stilin `labelRole`'ü ve `labelWeight`'i, etiketle kutu arasını `labelGap` verir.
- **Yardım metni ve hata.** `supportingText` kutunun altında yazar. `error` kenarlığı, etiketi, yardım metnini ve yazı imlecini `danger` rolüne çevirir; yardım metni o zaman neyin düzeltileceğini söyleyen mesajdır ve VoiceOver onu alanın adıyla birlikte okur.
- **İkonlar ve temizleme düğmesi.** `leadingIcon` metnin önünde, `trailingIcon` arkasında durur. `showClearButton` alan boş değilken onu boşaltan bir düğme gösterir; düğme yazı imlecini alanda bırakır.
- **Önek ve sonek.** `prefix` metnin önünde, `suffix` arkasında kutunun içinde duran sözlerdir: bir adresin baştaki parçası, bir sayının birimi. Yer tutucunun renginde yazılırlar ve metnin parçası değildirler; VoiceOver onları alanın adıyla birlikte okur. Yalnızca tek satırlık alan gösterir.
- **Uzunluk sınırı.** `maxLength` sınırı aşacak değişikliği bütünüyle geri çevirir ve kutunun altına sayacı yazar ("12/120"); `showCharacterCount: false` sayacı gizler.
- **Birkaç satır.** `singleLine: false` ile return tuşu yeni satır açar ve kutu metniyle birlikte `minLines`'tan `maxLines`'a kadar uzar. Daha uzun bir metin kutunun içinde kayar.
- **Klavye ve dönüşümler.** `keyboardType` klavyeyi seçer, `submitLabel` return tuşunun adını koyar, `onSubmit` o tuşa basılınca çalışır. Sayı yazılan ve return tuşuyla bir şey yapan alan klavyesini `numberKeyboard(withReturnKey: true)` ile ister: iPhone'un sayı tuş takımında return tuşu yoktur. `inputTransformation` yazılanı alana girmeden değiştirir; `outputTransformation` metni değiştirmeden nasıl gösterileceğini söyler. `textContentType` iOS'a alanın ne tuttuğunu söyler: alanı o doldurabilsin diye.
- **Odak, devre dışı ve salt okunur.** Odağı kutunun kenarlığı gösterir: `primary` renginde ve daha kalın, ayrıca bir halka çizilmez. Bir dialog'un ya da sheet'in altında kalan alan dinlenirken ve imleçsiz çizilir. `.disabled(true)` verilen alan odak almaz; `readOnly` alanın metni okunur ve kopyalanır, değiştirilemez.
- **Stil ve renkler.** `style` (`PantrixTextFieldStyle`) kutunun şeklini, ölçülerini ve kenarlığını, `colors` (`PantrixTextFieldColors`) renklerini değiştirir: yalnızca verilen alanlar. Devre dışı alan ne verilirse verilsin temanın devre dışı renklerindedir.
- **Yazının boyu.** Yazılan yazı ve yer tutucu stilin `textRole`'üyle yazılır: başkası verilmezse temanın `body`'si, 16 punto. Dynamic Type onu büyütür, kutu da onunla birlikte uzar. Sayfaya atlama alanı da onunla yazar.
- **Yazı yönü.** Metin, kendisi hangi yönde yazılırsa yazılsın, düzenin başladığı yerden başlar: Arapça bir formdaki e-posta adresi etiketinin tarafında durur. iOS 26'dan önce kendi harflerinin başladığı tarafta durur.

## TextFieldPlain: En yalın hâli
En az yazılan: bir `String` bağı ve bir etiket. Yazılan `name`'e yazılır, alttaki satır onu yazıldıkça gösterir.

Etiket kutunun üstünde durur ve yerinden oynamaz; etikete basmak da yazı imlecini kutuya koyar. Odağı kutunun kenarlığı gösterir. `tagKey` alanın test etiketini kurar: `TextField_<tagKey>`.

## TextFieldSearch: Etiketsiz bir arama alanı
Etiketi olmayan bir arama alanı: adını VoiceOver'a `accessibilityLabel` söyler. Yer tutucu da aynı şeyi söylediği için VoiceOver onu ayrıca duymaz: alan boşken adı iki kez söylenmez.

`leadingIcon` metnin önünde durur. Yuva içine konanı boyutlandırmaz; ikon, alanın stilindeki boyutu alır: `theme.style(PantrixTextFieldStyle.self).iconSize`. `showClearButton` alan boş değilken onu boşaltan düğmeyi gösterir; düğme yazı imlecini alanda bırakır.

`submitLabel(.search)` klavyenin return tuşunu "Ara" yapar, `onSubmit` o tuşa basılınca çalışır. Bir şey yazıp ona bas: uygulamanın snackbar'ı arananı söyler.

## TextFieldIcons: Önde ve arkada ikon
`leadingIcon` metnin önünde, `trailingIcon` arkasında durur: sağdan sola bir düzende yer değiştirirler. İkisi de ikincil yazı rengini alır; yuvaya konan bir yazı da, ikinci alandaki "kg" gibi, o renkte çizilir.

Temizleme düğmesi `trailingIcon`'dan önce durur. VoiceOver için kendi başına bir düğmedir, adı "Temizle".

## TextFieldPrefixAndSuffix: Önek ve sonek
`prefix` metnin önünde, `suffix` arkasında kutunun içinde duran sözlerdir: ilk alanda bir adresin baştaki parçası, ikincisinde bir sayının birimi. Yer tutucunun yazısında ve renginde çizilirler ve metnin parçası değildirler: kullanıcı onları yazmaz, silemez de; alanın metni yalnızca yazılandır, alttaki satır onu adresin ardına koyar. VoiceOver onları alanın adıyla birlikte okur. Birkaç satırlık bir alan onları göstermez.

## TextFieldSupportingTextAndError: Yardım metni ve hata
`supportingText` kutunun altında, küçük yazıyla durur. `error: true` olunca kenarlık, etiket, yardım metni ve yazı imleci `danger` rolüne döner; yardım metni o zaman neyin düzeltileceğini söyleyen mesajdır ve VoiceOver onu alanın adıyla birlikte okur. Birkaç harf yaz: kullanıcı adı dört karakterden kısa kaldıkça alan hatadadır ve kaç karakterin eksik olduğunu söyler.

Alan kendisi bir şey denetlemez: yazılanı `username`'e yazar, metnin yanlış olup olmadığını ve ne söyleneceğini ekran ondan çıkarır. Bir formda bunu formun kuralları yapar.

## TextFieldOptional: İsteğe bağlı alan ve etiketin yazısı
Boş kalabilecek bir alan: `optional` etiketin sonuna temanın dilinde "İsteğe bağlı" yazar ve VoiceOver onu etiketten sonra duyar. İkinci alanın etiketi stilinden yazılır: `labelRole` onu dipnot boyunda, `labelWeight` kalın, `labelGap` kutudan 8 punto yukarıda çizer. Aynı `optional`, `PantrixTextArea` ve `PantrixSecureTextField`'da da vardır.

## TextFieldHeldAsString: Kendi bağı olan alan
`text` bir bağdır ve son sözü bağ söyler: alan onun verdiğini gösterir ve kullanıcının her değişikliğini ona verir. Bağın tutmadığı değişiklik gösterilmez. Çoğu zaman olduğu gibi bir `@State`'tir; `Binding(get:set:)` ile kurulan bir bağ metni tutulduğundan başka türlü gösterebilir.

Burada tutulan metin, başka bir yerden yapıştırılmış gibi, iki satırlık bir adres; alan ise tek satırlık: bağ satır sonunu boşluk olarak verir ve ikinci satır kesilmez. Tutulan metin, kullanıcı değiştirene kadar olduğu gibi kalır.

## TextFieldValueLinesAndAction: En az ve en çok satır, return tuşu
`singleLine: false` verilen alan satırlarını `minLines` ve `maxLines` ile alır. İlk alan iki satır boyundadır ve dört satıra kadar uzar; oradan sonra metni içinde kaydırır.

Tek satırlık bir alanda return tuşu bir iş yapabilir: `submitLabel` üstünde ne yazdığını, `onSubmit` ne yaptığını söyler. İkisi de SwiftUI'ın kendisinindir. İkinci alana bir şey yazıp klavyenin return tuşuna bas: uygulamanın snackbar'ı yazılanı söyler.

## TextFieldSeveralLines: Birkaç satır ve karakter sayacı
`singleLine: false` ile `minLines: 3` kutuyu üç satır boyunda başlatır; kutu metniyle birlikte uzar ve return tuşu yeni satır açar.

`maxLength: 120` sınırı aşacak değişikliği bütünüyle geri çevirir: yazı sınırda durur, sığmayan bir yapıştırma hiç alınmaz. Bir kişinin tek karakter olarak gördüğü bir sayılır, emoji de. Sayaç kutunun altında, yardım metninin karşısında yazar. Kodla verilen metin kesilmez: sınırı aşıyorsa kullanıcı onu yine kısaltabilir.

## TextFieldFixedHeight: Yüksekliği sabit alan
`minLines` ile `maxLines` aynı olunca kutu, içinde ne olursa olsun, yüksekliğini korur: burada dört satır. Sığmayan metin kutunun içinde kayar; etiket üstünde, yardım metni ve sayaç altında kalır.

Temizleme düğmesine bas: metin boşalınca da kutu aynı boydadır.

## TextFieldTransformations: Giriş ve çıkış dönüşümleri
`inputTransformation` kullanıcının her değişikliğini alana girmeden görür: buradaki, yazılsın ya da yapıştırılsın, rakam olmayanı dışarıda bırakır. `maxLength` ile birlikte önce dönüşüm çalışır, sınır onun geçirdiğine uygulanır.

`outputTransformation` metni değiştirmeden nasıl gösterileceğini söyler: numaranın boşlukları yalnızca çizilir. "5321234567" yaz: kutuda "532 123 45 67" görünür, alttaki satırın okuduğu `phone` ise boşluksuzdur.

## TextFieldNumberAndAction: Sayı alanı ve return tuşu
Sayı yazılan ve yazılınca bir şey yapan alan klavyesini `numberKeyboard(withReturnKey: true)` ile ister. iPhone'un sayı tuş takımında return tuşu yoktur: on rakam ve bir silme tuşu; orada yazılan sayı gönderilemezdi. `withReturnKey` ile alan onun yerine sayılar ve noktalama klavyesini alır: rakamlarıyla açılır ve return tuşu vardır.

Bir adet yaz ve klavyenin return tuşuna bas: uygulamanın snackbar'ı adedi söyler. O klavyede işaretler ve, bir basış ötede, harfler de vardır: alan onları dışarıda bırakır (`inputTransformation`).

## TextFieldProfileForm: Forma bağlı alanlar
`field` alan `PantrixTextField` değerini, hatasını ve adını formdaki alanından alır. `tagKey` verilmez: alanın `id`'si otomasyon anahtarıdır (`TextField_<id>`). Boş bir alanın dışına çıkılırsa kuralın mesajı yardım metninin yerine geçer; hata ilk kez o zaman görünür.

İlk alanda return tuşu "Sonraki" der ve `onSubmit` odağı sonraki alana taşır. Son alana `form` verilir: return tuşu formu "Kaydet" düğmesi üzerinden gönderir ve hatalı bir alan varsa odak ona gider. İki alanı da boş bırakıp "Kaydet"e bas.

## TextFieldDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su alanı temanın devre dışı renkleriyle çizer: alan odak almaz, yazılamaz ve VoiceOver devre dışı olduğunu duyar.

`readOnly: true` yalnızca değiştirmeyi kapatır: alan renklerini korur ve metni yine kopyalanır. Kopyalamak için sipariş numarasına basılı tut.

## TextFieldOwnColors: Kendi renkleri
`colors` ile verilen renkler kullanılır, verilmeyenler temadaki rolünde kalır. İlk alanın renkleri sabit yazılmaz, temanın `success` rolünden alınır: koyu temada da yerini bulur. Kutunun dolgusu rolün yumuşak tonudur; yazı ve ikon o tonun üstünde okunan renktedir; kenarlık ve yazı imleci rolün kendi rengidir. Etiket, yardım metni ve hata rengi verilmemiştir: temadaki hâlleriyle kalır.

İkinci alanda yalnızca iki renk verildi, uygulamanın kendi moru: odaktaki kenarlık ve yazı imleci. Alana bas ve bir şey yazıp seç: seçimin tutamaçları ve zemini de imlecin rengini alır.

## TextFieldOwnStyle: Kendi stili
`style` bu alanın kendi stilidir: yalnızca verdiği değişir, gerisi temanın stilinden gelir.

İlk alan tam yuvarlak bir kutudur: `PantrixTextFieldStyle(shape: .full)`. İkincisi aynı stili alır ama birkaç satırlıdır: tam yuvarlak bir kutunun eğrisi metnin ilk satırına gireceği için alan `.large` ile çizilir. Üçüncüsünde `height` kutunun en az yüksekliğini büyütür; tek satır kutunun ortasında durur.

## TextFieldInteractions: Odağı ve imleci dışarıdan izlemek
İkisi de SwiftUI'ın kendi değiştiricisidir ve alanın ardına yazılır. `focused` alanı bir `@FocusState`'e bağlar: alanın odakta olup olmadığını söyler, ona yazmak da yazı imlecini alana koyar ya da oradan çıkarır. `onHover`, fareli ya da izleme dörtgenli bir iPad'deki gibi bir imlecin alanın üstünde olup olmadığını söyler. Alttaki satır ikisini de okur: alana bas, sonra imleci üstüne getir.

`onHover` alanın bütününü duyar: etiketin ve yardım metninin üstündeki imleç de sayılır.

## TextFieldPlacements: Sayaç ve etiketin yeri
Sayaç etiketin sonunda (`PantrixTextFieldStyle(countPlacement: .label)`), "İsteğe bağlı"nın durduğu yerde; etiket alanın başında bir sütunda (`labelPlacement: .start`, `labelWidth`), kutu onun yanında: geniş bir formun adları böyle hizalanır. Etiketi olmayan alan sayacını altında tutar. Doldurulması gereken alan (`required`) etiketinin sonuna temanın "Zorunlu" sözünü yazar.
