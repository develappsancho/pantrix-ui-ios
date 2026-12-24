Bir pencerenin ya da bir bölmenin altında, işlerin nasıl durduğunu söyleyen kısa bar: başında bir belgenin geçerliliği ve boyutu, sonunda imlecin satırı ve sütunu, metnin kodlaması. Düğmeleri bar'ın boyunda kalır ve bar'ın dışından da basılır.

- **Öğeler.** `start` ve `end` birer `PantrixStatusBarItem` listesidir: `.text` sözcükler, `.button` bir düğme, `.item` uygulamanın kendi öğesi, menüdeki sözcüğüyle.
- **Basış.** Bar 32, düğmeleri 24 punto yüksekliğindedir. Dokunma hedefinden küçük bir düğme, çizdiğinin dışından, bar'ın altından ve üstünden, yanlarındaki boşluğun yarısından da basılır. Bu yüzden bar'ın üstündekinin birkaç puntosu düğmenindir.
- **Sığmayan.** En düşük `priority`'den başlayarak sondaki "…" düğmesinin menüsüne düşer, eşitlerden sondaki önce; menüde bir düğme basılan, sözcükler okunan bir satırdır.
- **VoiceOver.** Bar tek bir gruptur, adı `accessibilityLabel` ya da temanın "Durum" sözü. `live: true` verilen sözcükler her değiştiğinde söylenir; imlecin konumu gibi her tuşta değişene verilmez. Seçili bir düğme seçili olarak okunur.
- **Tanılama.** Tanılama, düğmenin basıldığı alanı ölçer; yanındakilerin hedefinden az yer bıraktığı bir düğmeyi `smallTouchTarget` olarak bildirir.
- **Otomasyon.** `tagKey` ile bar `StatusBar_<tagKey>`, öğeleri bar'da da menüde de `Item_<key>`, "…" düğmesi `More_items` olur.
- **Stil ve renk.** `PantrixStatusBarStyle` yüksekliği, uçlardaki ve öğeler arasındaki yeri, `PantrixStatusBarColors` dolguyu, üstteki çizgiyi, sözcükleri ve seçili düğmenin rengini verir.

## StatusBarDocument: Bir belgenin durumu
Bir belgenin durumu, seçilen genişlikte: geçerli olduğu bir etiketle, boyutu özetini açan bir düğmeyle; sonunda imlecin yeri ve metnin düzeni. Daraldıkça önce metnin düzeni, sonra imlecin yeri "…" menüsüne düşer.

## StatusBarLive: Değişince söylenen bir durum
Okuyucunun beklediği bir durum: kaydedilirken "Kaydediliyor…", bitince "Kaydedildi". `live: true` verildiği için VoiceOver her değişikliği söyler. Bar'ın adı burada "Düzenleyicinin durumu"dur.

## StatusBarOwnLook: Kendi stili ve renkleri
Kendi stiliyle ve renkleriyle: daha alçak bir bar, uygulamanın dolgusu ve çizgisi, seçili düğmenin rengi.
