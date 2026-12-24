Dolgulu kutuda birkaç satırlık metin: bir yorum, bir mesaj, bir not. Etiket kutunun içindedir: alan boşken ve odakta değilken ilk satırın yerinde durur, alan odak alınca ya da metin yazılınca metnin üstüne çıkar. Kutu boşken en az satırı kadardır, yazıldıkça satır satır uzar, en çok satırına varınca metin kutunun içinde kayar. Kutusu ve yardım metni `PantrixFilledTextField`'ınkidir; onun stilini ve renklerini alır.

- **İki biçim.** `text` bağını alan biçim metni çağıranda tutar. `field` alan biçim değerini, hatasını ve adını formdaki alanından alır.
- **Satırlar.** `minLines` (varsayılan 3) kutunun en az, `maxLines` (varsayılan 8) en çok kaç satır olduğunu söyler. İkisine aynı sayı verilirse kutunun yüksekliği hep aynı kalır. `maxLines: .max` ile alan kendisine verilen yükseklikte, `.frame(height:)`, kalır ve metin kutunun içinde kayar.
- **Return yeni satırdır.** Yazılım klavyesinde de bağlı bir klavyede de öyledir. Göndermek `onSubmit`'tir: bağlı bir klavyede `⌘↩`.
- **Yumuşak sınır.** `maxLength` aşılabilir (`PantrixTextLimit.allow`, varsayılan): sayaç sınırı geçince ne kadar geçtiğini sözle yazar ("12 karakter fazla"); çerçeve, yardım metni ve sayaç `danger` rolünün rengine döner. Forma bağlı alanda sınırı aşan metinle form gönderilmez. `.block` sınırı aşan değişikliği bütünüyle geri çevirir. VoiceOver'a sayaç yazma durunca, sınırda ve sınırın ötesinde söylenir.
- **İkonlar ve temizleme düğmesi.** `leadingIcon`, `trailingIcon` ve `showClearButton` ilk satırın hizasında durur.
- **Stil, renkler ve yön.** `style` (`PantrixFilledTextFieldStyle`) ve `colors` (`PantrixFilledTextFieldColors`) dolgulu metin alanınınkilerdir. Sağdan sola bir düzende ikon ve temizleme düğmesi yer değiştirir.

## FilledTextAreaComment: Büyüyen bir yorum
Bir yorum alanı: boşken üç satırdır ve etiketi ilk satırın yerinde durur; alana basınca etiket metnin üstüne çıkar ve yer tutucu görünür. Yazıldıkça kutu satır satır uzar, sekiz satıra varınca metin kutunun içinde kayar. Cümle büyük harfle başlar: klavye öyle açılır.

`maxLength: 500` sayacı kutunun altına yazar. Alttaki satır metni yazıldıkça okur.

## FilledTextAreaFixedHeight: Yüksekliği verilen alan
Alana verilen yükseklik alanın bütününündür: `.frame(height: 200)`. `maxLines: .max` ile kutunun kendi en çok satırı yoktur: sayacın o yükseklikten bıraktığı yerde kalır ve sığmayan metin kutunun içinde kayar.

İkinci alana yükseklik verilmedi, onu satırları söyler: iki satırla başlar, `minLines: 2`, on satıra kadar uzar, `maxLines: 10`.

## FilledTextAreaSoftLimit: Yumuşak sınır ve sayaç
Sınır yumuşaktır: metin 140 karakteri geçebilir. Geçince sayaç ne kadar geçtiğini sözle yazar ("6 karakter fazla"); çerçeve, yardım metni ve sayaç `danger` rolünün rengine döner ve VoiceOver'a alanda neyin yanlış olduğu söylenir: "Çok uzun". Uzun bir metni yapıştır: bütünüyle alınır, istediğin yerden kısaltabilirsin.

VoiceOver açıkken sınırı geçecek kadar yaz ve dur: sayaç, yazma durduktan sonra bir kez söylenir.

## FilledTextAreaBlockedLimit: Aşılamayan sınır
`overLimit: .block` sınırı aşacak değişikliği bütünüyle geri çevirir: yazı sınırda durur, sığmayan bir yapıştırma hiç alınmaz.

Böyle bir değişiklik bağa da hiç yazılmaz: ekranın durumunda yalnızca alanın aldığı metin vardır.

## FilledTextAreaSubmit: ⌘↩ ile göndermek
`onSubmit` bağlı bir klavyede `⌘↩` ile çağrılır; return tuşu tek başına yeni satır açar. Yazılım klavyesinde bu tuşlar olmadığı için alanın altında bir "Gönder" düğmesi de var. Bir mesaj yaz ve `⌘↩`'a ya da "Gönder"e bas: uygulamanın snackbar'ı mesajın gönderildiğini söyler ve alan boşalır.

`⌘↩` olay olarak bildirilir (`submit`); yazılan metin hiç bildirilmez.

## FilledTextAreaForm: Forma bağlı alan
`field` alan `PantrixFilledTextArea` değerini, hatasını ve adını formdaki alanından alır: `tagKey` verilmez, alanın `id`'si otomasyon anahtarıdır (`FilledTextArea_<id>`). `form` verilince `⌘↩` formu "Kaydet" düğmesi gibi gönderir.

Sınır yumuşaktır, ama form sınırı aşan metinle gönderilmez: alan "Çok uzun" hatasına düşer, sayaç ne kadar fazla olduğunu söyler ve odak alana gider. Alanı boş bırakıp ya da 160 karakteri geçip "Kaydet"e bas.

## FilledTextAreaDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su alanı temanın devre dışı renkleriyle çizer: alan odak almaz, yazılamaz ve VoiceOver onu soluk diye okur.

`readOnly: true` yalnızca değiştirmeyi kapatır: alan renklerini korur, metni kaydırılır ve uzun basınca kopyalanır. Onun için klavye açılmaz.

## FilledTextAreaOwnColorsAndStyle: Kendi renkleri ve stili
`colors` ve `style` dolgulu metin alanınınkilerdir: `PantrixFilledTextFieldColors` ve `PantrixFilledTextFieldStyle`. Verilen renkler kullanılır, verilmeyenler temadaki rolünde kalır. İlk alanın odaktaki çerçevesi, imleci ve temizleme düğmesinin çarpısı uygulamanın kendi morudur.

İkinci alanın stili kutuyu `.extraLarge` ile daha yuvarlak çizer ve iç boşluğunu büyütür.

## FilledTextAreaRightToLeft: Sağdan sola
Sağdan sola bir düzende etiket, metin ve ikon sağdan başlar, temizleme düğmesi ile sayaç solda durur: satırın sonu oradadır.
