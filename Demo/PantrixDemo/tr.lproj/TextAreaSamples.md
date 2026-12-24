Birkaç satırlık metin: bir yorum, bir mesaj, bir not. Kutu boşken en az satırı kadardır, yazıldıkça satır satır uzar, en çok satırına varınca metin kutunun içinde kayar. Etiketi, kutusu ve yardım metni `PantrixTextField`'ınkidir; onun stilini ve renklerini alır.

- **İki biçim.** `text` bağını alan biçim metni çağıranda tutar. `field` alan biçim değerini, hatasını ve adını formdaki alanından alır.
- **Satırlar.** `minLines` (varsayılan 3) kutunun en az, `maxLines` (varsayılan 8) en çok kaç satır olduğunu söyler. İkisine aynı sayı verilirse kutunun yüksekliği hep aynı kalır. `maxLines: .max` ile alan kendisine verilen yükseklikte, `.frame(height:)`, kalır ve metin kutunun içinde kayar.
- **Return yeni satırdır.** Yazılım klavyesinde de bağlı bir klavyede de öyledir. Göndermek `onSubmit`'tir: bağlı bir klavyede `⌘↩`. Yazılım klavyesinde bu tuşlar yoktur; ekran bir gönder düğmesi de verir.
- **Yumuşak sınır.** `maxLength` aşılabilir (`PantrixTextLimit.allow`, varsayılan): sayaç sınırı geçince ne kadar geçtiğini sözle yazar ("12 karakter fazla"); etiket, kenarlık ve sayaç `danger` rolünün rengine döner. Sığmayan bir yapıştırma bütünüyle alınır, kullanıcı dilediği yerden kısaltır. Forma bağlı alanda sınırı aşan metinle form gönderilmez. `.block` metin alanındaki gibi sınırı aşan değişikliği bütünüyle geri çevirir.
- **Sayaç ve VoiceOver.** Sayaç sınıra kadar "120/500" yazar. VoiceOver'a yazma durunca, sınırda ve sınırın ötesinde söylenir: her tuşta söylenseydi klavyenin kendi harf okumasının üstüne konuşurdu.
- **İkonlar ve temizleme düğmesi.** `leadingIcon`, `trailingIcon` ve `showClearButton` ilk satırın hizasında durur, kutunun ortasında değil.
- **Klavyeyi kapatmak.** iPhone'da birkaç satırlık alanın klavyesinde onu kapatan tuş yoktur. Ekranın kökündeki `.clearFocusOnTap()` alanın dışına dokununca odağı bırakır ve klavye kapanır; bu katalog da böyle yapar.
- **Stil, renkler ve yön.** `style` (`PantrixTextFieldStyle`) ve `colors` (`PantrixTextFieldColors`) metin alanınınkilerdir. Sağdan sola bir düzende ikon ve temizleme düğmesi yer değiştirir.

## TextAreaComment: Büyüyen bir yorum
Bir yorum alanı: boşken üç satırdır, yazıldıkça satır satır uzar ve sekiz satıra varınca metin kutunun içinde kayar. Cümle büyük harfle başlar: klavye öyle açılır.

`maxLength: 500` sayacı kutunun altına yazar. Alttaki satır metni yazıldıkça okur.

## TextAreaFixedHeight: Yüksekliği verilen alan
Alana verilen yükseklik alanın bütününündür: `.frame(height: 200)`. `maxLines: .max` ile kutunun kendi en çok satırı yoktur: etiketin ve sayacın o yükseklikten bıraktığı yerde kalır ve sığmayan metin kutunun içinde kayar.

İkinci alana yükseklik verilmedi, onu satırları söyler: iki satırla başlar, `minLines: 2`, on satıra kadar uzar, `maxLines: 10`.

## TextAreaSoftLimit: Yumuşak sınır ve sayaç
Sınır yumuşaktır: metin 140 karakteri geçebilir. Geçince sayaç ne kadar geçtiğini sözle yazar ("6 karakter fazla"); etiket, kenarlık ve sayaç `danger` rolünün rengine döner ve VoiceOver'a alanda neyin yanlış olduğu söylenir: "Çok uzun". Uzun bir metni yapıştır: bütünüyle alınır, istediğin yerden kısaltabilirsin.

VoiceOver açıkken sınırı geçecek kadar yaz ve dur: sayaç, yazma durduktan sonra bir kez söylenir.

## TextAreaBlockedLimit: Aşılamayan sınır
`overLimit: .block` sınırı aşacak değişikliği bütünüyle geri çevirir: yazı sınırda durur, sığmayan bir yapıştırma hiç alınmaz.

Böyle bir değişiklik bağa da hiç yazılmaz: ekranın durumunda yalnızca alanın aldığı metin vardır.

## TextAreaSubmit: ⌘↩ ile göndermek
`onSubmit` bağlı bir klavyede `⌘↩` ile çağrılır; return tuşu tek başına yeni satır açar. Yazılım klavyesinde bu tuşlar olmadığı için alanın altında bir "Gönder" düğmesi de var. Bir mesaj yaz ve `⌘↩`'a ya da "Gönder"e bas: uygulamanın snackbar'ı mesajın gönderildiğini söyler ve alan boşalır.

`⌘↩` olay olarak bildirilir (`submit`); yazılan metin hiç bildirilmez.

## TextAreaForm: Forma bağlı alan
`field` alan `PantrixTextArea` değerini, hatasını ve adını formdaki alanından alır: `tagKey` verilmez, alanın `id`'si otomasyon anahtarıdır (`TextArea_<id>`). `form` verilince `⌘↩` formu "Kaydet" düğmesi gibi gönderir.

Sınır yumuşaktır, ama form sınırı aşan metinle gönderilmez: alan "Çok uzun" hatasına düşer, sayaç ne kadar fazla olduğunu söyler ve odak alana gider. Alanı boş bırakıp ya da 160 karakteri geçip "Kaydet"e bas.

## TextAreaDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su alanı temanın devre dışı renkleriyle çizer: alan odak almaz, yazılamaz ve VoiceOver onu soluk diye okur.

`readOnly: true` yalnızca değiştirmeyi kapatır: alan renklerini korur, metni kaydırılır ve uzun basınca kopyalanır. Onun için klavye açılmaz.

## TextAreaOwnColorsAndStyle: Kendi renkleri ve stili
`colors` ve `style` metin alanınınkilerdir: `PantrixTextFieldColors` ve `PantrixTextFieldStyle`. Verilen renkler kullanılır, verilmeyenler temadaki rolünde kalır. İlk alanın odaktaki kenarlığı, imleci ve temizleme düğmesinin çarpısı uygulamanın kendi morudur.

İkinci alanın stili kutuyu `.large` ile daha yuvarlak çizer ve iç boşluğunu büyütür.

## TextAreaRightToLeft: Sağdan sola
Sağdan sola bir düzende etiket, metin ve ikon sağdan başlar, temizleme düğmesi ile sayaç solda durur: satırın sonu oradadır.

## TextAreaTapOutside: Dışarı dokununca klavye kapanır
iPhone'da birkaç satırlık alanın klavyesinde onu kapatan tuş yoktur. `.clearFocusOnTap()` bu sütunun boş bir yerine dokunulunca odağı bırakır ve klavye kapanır. Alana ya da bir düğmeye dokunmak onlarındır: imleç yer değiştirir, düğme işini yapar. Kaydırmak dokunuş sayılmaz.

Uygulamanın kökü de aynısını yapar: bu katalogda sayfanın herhangi bir boş yerine dokunmak klavyeyi kapatır.
