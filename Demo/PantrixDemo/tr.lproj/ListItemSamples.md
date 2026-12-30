Bir listenin satırı: bir başlık, onu başlatan ve bitiren şey, altında bir iki satır. Bir gelen kutusunun, ayarların ya da arama sonuçlarının satırı.

- **Satırlar.** Başlık satırın adıdır; `supportingText` altında daha küçük ve sessiz bir iki satır, `overline` üstünde kısa bir satır, `trailingText` başlığın satırının sonunda, onun taban çizgisinde kısa bir yazıdır: bir saat, bir sayı, bir ayarın değeri. Açıklama `supportingMaxLines` satırda kesilir, varsayılanı iki.
- **Açıklamanın başı.** `supportingLeading` açıklamanın satırını başlatır: bir etiket, küçük bir ikon, bir nokta. Açıklamanın ilk satırıyla ortalanır; ikisine yer yetmeyince açıklama kesilir.
- **Başı ve sonu.** `leading` satırı başlatır (ikon, avatar, resim), `trailing` bitirir (rozet, etiket, anahtar). İkisi de satırın sessiz rengini alır. `chevron` satırın sonuna başka bir ekrana götürdüğünü söyleyen bir ok başı koyar; sağdan sola düzende döner ve okunmaz.
- **Basmak ve seçmek.** `action` verilen satır tek bir hedeftir, en az bir parmağa gereken 44 punto kadar yüksektir; basışı, imlecin altında hafif bir dolguyu ve odak halkasını kendi kenarlarının içinde gösterir. `selected` satırı ana rolün container rengiyle doldurur ve VoiceOver'a seçili olduğunu söyler.
- **Tek öğe.** VoiceOver satırı bir bütün olarak duyar: üst satır, başlık, sondaki yazı, açıklama. Sondaki bir anahtar ya da düğme kendi başına bir öğe olarak kalır.
- **Satırın kendisi denetim.** `checked` verilen satır bütünüyle bir anahtardır, `control: .checkbox` ile bir onay kutusu: neresine basılsa çevrilir, VoiceOver'a tek bir denetimdir ve ötekilerle aynı hizada durur. `controlPosition` denetimi satırın sonuna ya da başına koyar.
- **Çizgi.** `divider` satırın altına çizgi çizer: `.full` boydan boya, `.inset` yazının başladığı yerden, iOS'un listelerindeki gibi.
- **Yükseklik ve yazı.** Satırlar iOS'unkilerdir: bir, iki ve üç satır yazıyla en az 44, 60 ve 76 punto. Başlık temanın `body`, açıklama `label` yazısıyla yazılır; `headlineStyle`, `supportingTextStyle` ve `trailingTextStyle` onları değiştirir.
- **Boyut.** `size` satırın en az yüksekliğini dört adımdan seçer: `.extraSmall` bir menünün, `.small` bir panelin eylemlerinin, `.medium` platformun kendi satırı, `.large` büyük bir işaretle ya da bir sayıyla başlayan satır. Her adımın yüksekliklerini tema verir (`PantrixListItemStyle`'ın `extraSmall`, `small`, `medium` ve `large`'ı).

## ListItemInbox: Gelen kutusu
Bir gelen kutusu: kim yazdı, ne zaman, ne hakkında. Bir satıra basmak onu seçer; seçili satır dolar. Çizgiler avatarların sütununu bölmeden yazının başladığı yerden çizilir.

## ListItemSettings: Ayarlar
Ayarlar: başka bir ekrana götüren satırların sonunda bir ok başı, değeri olanda onun önünde değeri var. Bildirimlerin satırı basılmaz; sonundaki anahtar kendi başına bir denetimdir. Kapalı bir satır basılmaz ve soluk yazılır.

## ListItemThreeLines: Üç satır
Üç satır, okunur ve basılmaz: üstte tarih, altta iki satıra kadar açıklama, sonda bir etiket. Üç satırlık satırda baştaki ve sondaki öğe satırın üstünde durur.

## ListItemFound: Aramanın bulduğu
Bir arama sonucu: başlıkta aranan söz kalın yazılır (`AttributedString` alan `PantrixListItem`), açıklama nerede bulunduğunu söyler.

## ListItemSupportingMark: Açıklamanın başındaki işaret
Açıklamanın başında kendi işareti (`supportingLeading`): paylaşılan bir dosyanın durumu bir etiketle, favori olduğu küçük bir ikonla, dosyayı kimin değiştirdiğinden önce. İşaret açıklamanın satırıyla ortalanır; dar bir ekranda önce açıklama kesilir. İkon yalnızca bir resimdir, dediğini açıklama sözle de yazar.

## ListItemControls: Satırın kendisi anahtar
Satırın kendisi bir denetim: ilk ikisi birer anahtar, altındakiler birer onay kutusu, kutuları başta (`controlPosition`). Satırın neresine basarsan bas çevrilir; yazıları, başka bir ekrana götüren üstteki satırınkiyle aynı yerden başlar. Kendi başına basılan bir anahtar `trailing`'e konur.

## ListItemSizes: Dört boyut
`size` satırın en az yüksekliğini ailenin bir adımından alır: aynı satır dört boyutta, 36, 40, 44 ve 52 punto. Bir menünün sık satırı, bir panelin eylemleri, platformun kendi satırı ve bir sayıyı okuyan uzun satır. Basılan bir satır, hangi adımda olursa olsun, bir parmağa gereken 44 puntodan alçak olmaz.

## ListItemOwn: Kendi stili ve renkleri
Kendi stili ve renkleri: iki satırlık satır 60 yerine 52 punto (`PantrixListItemStyle`'ın `medium` adımı), başlık temanın `callout` rolüyle, seçili satır bir başarı rengiyle (`PantrixListItemColors`), açıklama `footnote` yazısıyla (`supportingTextStyle`), fiyat kod yazısıyla (`trailingTextStyle`).
