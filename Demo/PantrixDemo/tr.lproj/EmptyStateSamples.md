Bir yerin gösterecek bir şeyi yokken gösterdiği: ilk öğesinden önceki bir liste, hiçbir şey bulamayan bir arama, bir belge bekleyen bir bölme. Yerin ne için olduğunu ve orada ne yapılacağını söyler, yapmanın yolunu da verir.

- **Parçaları.** Temanın nötr dolgusunda bir dairede `icon`, `title` yazısında başlık, altında `callout` yazısında `description` ve hepsinin altında `action`: uygulamanın kendi düğmesi, uygulamanın etiketlediği ve basışını duyduğu. Yalnızca başlık gerekir.
- **Kutu ve yazı.** `PantrixEmptyStateStyle`'ın `iconShape`'i dairenin yerine köşeli bir kutu verir; `titleRole`, `titleWeight`, `descriptionRole` ve `descriptionWeight` başlığın ve açıklamanın yazısını temanın başka bir basamağına ve kalınlığına taşır.
- **Yeri.** Verilen genişliği doldurur ve ortasında durur. Başlıkla açıklama geniş bir yerde stilin `maxTextWidth`'inden, 360 puntodan, geniş akmaz: bütün bir pencere boyunca akan bir satır okunmaz.
- **Ekran okuyucu.** VoiceOver başlıkla açıklamayı tek parça okur, eylemi onlardan sonra, düğme olarak. İkon okunmaz: ne gösterdiğini başlık söyler.
- **Ölçüler.** Daire 64, ikon 32, hepsinin çevresindeki boşluk 24 puntodur (`PantrixEmptyStateStyle`).
- **Kendi renkleri.** `PantrixEmptyStateColors` dairenin, ikonun, başlığın ve açıklamanın rengini verir; verilmeyen temada kalır.
- **Otomasyon.** `tagKey` ile boş hâl `EmptyState_<tagKey>` olur; eylemin düğmesi kendi etiketini taşır.

## EmptyStateList: Henüz boş bir liste
Henüz bir şeyi olmayan bir liste: ikon listenin neyi tuttuğunu, başlık neyin olmadığını, açıklama oraya nasıl bir şey geleceğini söyler. Uzun bir açıklama en geç 360 puntoda alt satıra geçer ve ortalı kalır.

## EmptyStateSearch: Hiçbir şey bulamayan bir arama
Hiçbir şey bulamayan bir arama: eylem okuru bulunacak bir şeye geri götürür. Düğme uygulamanındır; boş hâl onu açıklamanın altına koyar, etiketini ve basışını uygulama verir. Burada süzgeci temizlemek siparişleri geri getirir, "Yeniden ara" boş hâli yeniden gösterir.

## EmptyStatePageState: Bir sayfanın durumu
Bir sayfanın durumu: verinin toplanacağı bir anahtar yokken bir panonun yerinde duran kart. İkon dairede değil, `iconShape` ile temanın `.medium` köşeli bir kutusunda, uyarının yumuşak renginde durur. Başlık daha kalın, açıklama temanın `footnote`'uyla daha küçük yazılır.

## EmptyStateInACard: Bir kartın içinde, kendi stili ve renkleriyle
Bir kartın içinde, kartın kendi dolgusunda: daha küçük bir daire ve daha az boşluk (`PantrixEmptyStateStyle`), dairesi ve ikonu uygulamanın kendi renginde (`PantrixEmptyStateColors`). İkinci kartta yalnızca bir başlık var: daire de açıklama da gerekmez.
