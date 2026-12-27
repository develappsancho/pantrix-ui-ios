Etiketi kutusunun içinde duran metin alanı. Etiket, alan boşken ve odakta değilken yazının yerinde durur; alana odaklanılınca ya da bir şey yazılınca yazının üstündeki kendi satırına çıkar. Kutu dinlenirken dolguludur ve çerçevesi yoktur; odakta `primary`, hatada `danger` rengiyle çerçevelenir.

Altındaki metin alanı `PantrixTextField`'ınkidir, etrafındaki çizim başkadır: ikisi de `text` ya da bir formun `field`'ını, aynı klavyeyi, dönüşümleri, sınırı ve ikonları alır. Ötekinin kutusunun çevresinde duranlar burada yoktur: `prefix`, `suffix`, `optional` ve `required`.

- **Kutunun içindeki etiket.** `label` dinlenirken yazının yerinde ve yazının boyutundadır; odakta ya da bir metin varken küçülür ve kendi satırına çıkar. Etiketi olmayan alanda metin kutunun ortasında durur.
- **Yer tutucu.** `placeholder` etiket yerinden çıkmışken görünür: alan boş ve odaktayken. Etiketi olmayan alanda alan boş olduğu sürece görünür.
- **Dolgu ve çerçeve.** Kutu dinlenirken dolguludur ve renkler bir çerçeve vermedikçe çerçevesizdir. Odakta ve hatada dolgu yüzey rengine döner ve kutu çerçevelenir; imleç üstündeyken de bir çerçeve alır. Devre dışı alanın dolgusu yoktur.
- **Yardım metni ve hata.** `supportingText` kutunun altında yazar. `error` çerçeveyi, yardım metnini ve yazı imlecini `danger` rolüne çevirir ve VoiceOver mesajı alanın adıyla birlikte okur; etiket kendi renginde kalır.
- **Birkaç satır.** `singleLine: false` ile kutu `minLines` kadar boyludur, `maxLines`'a kadar uzar ve oradan sonra metni içinde kaydırır.
- **İkonlar, temizleme düğmesi, sayaç.** `leadingIcon` etiketin ve metnin önünde, `trailingIcon` arkasında durur. `showClearButton` alanı boşaltan düğmeyi gösterir; `maxLength` uzunluğu sınırlar ve sayacı yazar.
- **Klavye ve dönüşümler.** `inputTransformation` ve `outputTransformation` metin alanınınkilerle aynıdır; SwiftUI'ın klavye için kendi değiştiricileri de öyle: `keyboardType`, `textContentType`, `submitLabel` ve `onSubmit`.
- **İki başlatıcı.** `text` alan, yazılanı bir `String` bağına yazar. `field` alan değerini, hatasını ve adını formdaki alanından alır.
- **Stil ve renkler.** `style` (`PantrixFilledTextFieldStyle`) kutunun şeklini ve ölçülerini, `colors` (`PantrixFilledTextFieldColors`) renklerini değiştirir: yalnızca verilen alanlar. Devre dışı alan ne verilirse verilsin dolgusuzdur ve temanın devre dışı yazı rengindedir.
- **Yazının boyu.** Yazılan yazı, dinlenen etiket ve yer tutucu stilin `textRole`'üyle yazılır: başkası verilmezse temanın `body`'si, 16 punto. Dynamic Type onu büyütür, kutu da onunla birlikte uzar.
- **Otomasyon.** `tagKey` ile alan `FilledTextField_<tagKey>`, temizleme düğmesi `FilledTextFieldClear_<tagKey>` adını alır. Alan odağı aldığını ve temizlendiğini bildirir, metnini asla.

## FilledTextFieldPlain: En yalın hâli
En az yazılan: bir `String` bağı ve bir etiket. Etiket kutunun içindedir: alan boşken ve odakta değilken yazının yerinde durur. Alana bas: etiket yazının üstündeki kendi satırına çıkar ve yazıya yer açar. Alan boş bırakılıp çıkılırsa yerine döner.

Yazılan `city`'ye yazılır: alttaki satır onu yazıldıkça gösterir.

## FilledTextFieldLabelAndPlaceholder: Etiket ve yer tutucu
İlk alan boş: etiket yazının yerinde durur ve yer tutucu görünmez. Alana bas: etiket yukarı çıkar, yer tutucu onun bıraktığı yerde belirir. Yer tutucu bir etiket değildir; ne yazılacağına bir örnek verir.

İkinci alanda bir metin var, etiketi bu yüzden hep yukarıdadır. Üçüncünün etiketi yok: metin kutunun ortasında durur, yer tutucu alan boş olduğu sürece görünür ve alanın adını VoiceOver'a `accessibilityLabel` söyler.

## FilledTextFieldSupportingTextAndError: Yardım metni ve hata
`supportingText` kutunun altında durur. `error: true` kutuyu `danger` rengiyle çerçeveler; yardım metni ve yazı imleci de o renge döner ve VoiceOver mesajı alanın adıyla birlikte okur. Etiket kendi renginde kalır: hatayı çerçeve ve mesaj söyler. Dolgu, odakta olduğu gibi, yüzey rengine döner.

Alan hatada başlar. Boşluğu sil: çerçeve hatanın renginden çıkar ve hata mesajının yerini yardım metni alır.

## FilledTextFieldSearch: İkon, temizleme düğmesi ve return tuşu
`leadingIcon` etiketin ve metnin önünde durur. Yuva içine konanı boyutlandırmaz; ikon, dolgulu alanın stilindeki boyutu alır: `theme.style(PantrixFilledTextFieldStyle.self).iconSize`. `showClearButton` alan boş değilken onu boşaltan düğmeyi gösterir; düğme yazı imlecini alanda bırakır.

`submitLabel(.search)` klavyenin return tuşunu "Ara" yapar; `onSubmit` o tuşa basılınca çalışır. Bir şey yazıp ona bas: uygulamanın snackbar'ı arananı söyler.

## FilledTextFieldTransformations: Giriş ve çıkış dönüşümleri
`inputTransformation` rakam olmayanı dışarıda bırakır; `maxLength: 4` onun geçirdiğine uygulanır. `outputTransformation` ay ile yılın arasına bir eğik çizgi çizer: çizgi metne girmez.

"1228" yaz: kutuda "12/28" görünür, alttaki satırın okuduğu `expiry` ise dört rakamdır.

## FilledTextFieldTransferForm: Bir para gönderme formu
Bir para gönderme formu, iki başlatıcı bir arada. İlk iki alan forma bağlıdır: değerini, hatasını ve adını formdaki alanından alır; boş bırakılıp çıkılırsa kuralın mesajı kutunun altında görünür ve kutu hata rengiyle çerçevelenir. Tutar ve açıklama ekranın kendi `text`'idir. Tutar yalnızca rakam alır, en çok yedi; sayacı `showCharacterCount: false` ile gizlenmiştir.

Açıklama üç satır yüksekliğindedir: sığmayan metin kutunun içinde kayar. Form gönderilirken okunur: snackbar onu söyler.

İlk üç alanda klavyenin return tuşu "Sonraki" der ve `onSubmit` bir `@FocusState` ile odağı sonraki alana taşır. Alanları boş bırakıp "Gönder"e bas: form gönderilmez, hatalı ilk alan odağı alır.

## FilledTextFieldFixedHeight: Yüksekliği sabit alan
`minLines` ile `maxLines` aynı olunca kutu, içinde ne olursa olsun, yüksekliğini korur: burada dört satır. Etiket kutunun içinde, metnin üstünde kalır; sığmayan metin onun altında kayar.

## FilledTextFieldDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su alanın dolgusunu kaldırır: devre dışı alan, üstünde durduğu zeminde temanın devre dışı yazı rengiyle çizilir, odak almaz ve VoiceOver devre dışı olduğunu duyar. `colors` ne verirse versin böyledir: devre dışı bir alan uygulamanın her yerinde aynı görünür.

`readOnly: true` verilen alanın dolgusu ve renkleri yerindedir, metni de yine kopyalanır: kopyalamak için IBAN'a basılı tut. Yalnızca değiştirilemez.

## FilledTextFieldOwnColors: Kendi renkleri
`colors` ile verilen renkler kullanılır, verilmeyenler temadaki rolünde kalır. İlk alanın renkleri temanın `info` rolünden alınır. Dinlenirken dolgu rolün yumuşak tonudur; etiket ve yazı o tonun üstünde okunan renktedir, temizleme düğmesinin çarpısı da öyle. Odakta ve imleç üstündeyken çerçeve rolün kendi rengidir. Odaktaki dolgu, yer tutucu, yardım metni ve hata rengi verilmemiştir: temadaki hâlleriyle kalır.

İkinci alan aynısını uygulamanın kendi moruyla yapar: temanın hiçbir rolünde olmayan bir renk. Alana bas: çerçeve ve yazı imleci mordur, dolgu odakta temanın yüzey rengine döner.

## FilledTextFieldOwnStyle: Kendi stili
`style` bu alanın kendi stilidir: yalnızca verdiği değişir, gerisi temanın stilinden gelir.

İlk alanın kutusu tam yuvarlaktır: `PantrixFilledTextFieldStyle(shape: .full)`. İkincinin köşeleri küçüktür ve `borderWidth: 2` ile çerçevesi kalındır. Çerçeve odakta, hatada ve imleç üstündeyken görünür; dinlenirken kutunun çerçevesi yoktur.

Üçüncüsü boşken de içinde metin varken göründüğü gibidir. `keepsLabelRaised` etiketi kutunun üstünde küçük tutar, altında yer tutucu durur; `textWeight` yazılanı yarı kalın yazar, `PantrixFilledTextFieldColors`'ın `outline`'ı kutuya dinlenirken de bir çerçeve verir.
