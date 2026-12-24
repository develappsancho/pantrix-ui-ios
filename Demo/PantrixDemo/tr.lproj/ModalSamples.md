Uygulamanın kendi modal katmanı: bütün pencerenin üstünde bir scrim ve onun üstünde uygulamanın çizdiği içerik. Dialog'un ve komut paletinin üstünde durduğu katmandır; ikisinin de çizmediği bir katman için: kendi süzgeçleri olan bir arama, büyük gösterilen bir resim, telefonda bütün ekranı kaplayan bir düzenleyici.

- **Onu ne kapatır.** Modal, `visible` bağı true olduğu sürece görünür. Scrim'e basmak, Escape ve VoiceOver'ın kapatma hareketi bağı false yapar; içerikte modalı bitiren bir denetim bunu kendisi yapar. İçerik temanın hareketiyle girer ve çıkar; kapandıktan sonra modalın hiçbir şeyi çizilmez.
- **Klavye onundur.** Modal açılınca sayfada yazılan alan klavyesini kapatır ve modaldaki hiçbir alan odağı kendiliğinden almaz: klavye istenmeden açılmaz.
- **Yeri.** `position` içeriği pencerenin ortasına ya da üstüne koyar: `.top`, alanı yerinde kalan bir arama için. `margin` içerikle pencerenin güvenli alanı arasında kalan boşluktur; scrim'in parçasıdır.
- **Kendi sayfası.** Boşluksuz bir `margin`, kendini dolduran içerik ve temanın zemini olan bir `scrimColor` modalı telefonda bir sayfa yapar.
- **VoiceOver.** VoiceOver modal açılınca içine geçer ve içinde kalır; `paneTitle` modalın adıdır. Scrim, içerikten sonra tek bir "Kapat" düğmesidir.
- **Katlanma.** Bir katlanma pencereyi ikiye bölünce içerik bir yarıda kalır: açıldığı yarıda, ya da masada katlanmış duran bir telefonun üstüne konan bir modal için üst yarıda. Bir pencere çiziminin içinde açılan modal o çizimi pencere sayar.

## ModalSearch: Üstte bir arama
Kendi aramanız, pencerenin üstünde: alan yerinde kalır, sonuçlar altında büyüyüp küçülür. Escape ya da scrim'e basmak kapatır; bir sonuca basmak da.

## ModalPage: Kendi sayfası
Telefonda bir sayfa: boşluksuz bir `margin`, temanın zemini olan scrim ve kendini dolduran içerik. Pencerenin çubuklarının arkası da zeminin renginde kalır.

## ModalDecision: Bir karar isteyen
Bir karar verilmeden kapanmayan bir modal: scrim'e basmak, Escape ve VoiceOver'ın kapatma hareketi bir şey yapmaz (`dismissOnScrimClick` ve `dismissOnBack` false); içerikteki iki düğmeden biri seçilir.
