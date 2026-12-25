## PantrixCarousel

> Slides one beside another, one of them on screen: pictures, cards, the steps of an introduction.
Yan yana duran slaytlar, biri ekranda: resimler, kartlar, bir tanıtımın adımları.

> A swipe turns them, and what is under them says where the carousel is: a dot for each slide, a count, or nothing. Under a finger the dots are one thing to press: before their middle for the slide before, and after it for the slide after. A pointer presses the dot of the slide it asks for. While a pointer is over the carousel, or the keyboard's focus is in it, two buttons turn the slides back and on. The arrow keys turn them, and Home and End go to the first and the last.
Kaydırmak onları çevirir. Carousel'in nerede olduğunu altlarında duran söyler: her slayt için bir nokta, bir sayaç ya da hiçbir şey. Parmak için noktalar basılacak tek bir şeydir: ortalarından öncesi önceki slayt, sonrası sonraki slayt içindir. Bir imleç, istediği slaydın noktasına basar. İmleç carousel'in üstündeyken ya da klavyenin odağı içindeyken iki düğme slaytları geri ve ileri çevirir. Ok tuşları onları çevirir, Home ve End ilkine ve sonuncusuna gider.

> With `autoAdvanceMillis` the carousel turns by itself. It waits while the reader holds a slide, while a pointer is over it and while the keyboard's focus is in it, and has a button that stops it and lets it turn again. Where less motion is asked for it does not turn by itself at all.
`autoAdvanceMillis` ile carousel kendiliğinden ilerler. Okuyucu bir slaydı tutarken, bir imleç üstündeyken ve klavyenin odağı içindeyken bekler; onu durduran ve yeniden başlatan bir düğmesi vardır. Daha az hareket istendiğinde kendiliğinden hiç ilerlemez.

> The slides are as tall as the slide on screen, and on the way to a taller or a lower one as tall as the way between the two is far gone. A screen reader is told where the carousel is whenever that changes, as "Slide 2 of 5".
Slaytlar ekrandaki slayt kadar yüksektir; daha yüksek ya da daha alçak bir slayda geçerken yükseklik, geçiş ne kadar ilerlediyse ikisinin arasında o kadar ilerlemiştir. Carousel'in nerede olduğu her değiştiğinde ekran okuyucuya "Slayt 2 / 5" gibi söylenir.

### accessibilityLabel

> What the carousel holds, for a screen reader: "Featured products".
Ekran okuyucu için carousel'in ne tuttuğu: "Öne çıkan ürünler".

### autoAdvanceMillis

> How long the carousel stays on a slide before it turns to the next by itself, or nought for one that is turned by its reader alone. Long enough to read a slide in: five seconds or more.
Carousel'in kendiliğinden sonrakine geçmeden önce bir slaytta ne kadar kaldığı; yalnızca okuyucusunun çevirdiği bir carousel için sıfır. Bir slaydı okumaya yetecek kadar uzun: beş saniye ya da daha fazla.

### colors

> The carousel's own colours for what is under the slides, in place of the theme's.
Carousel'in slaytların altındakiler için kendi renkleri, temanınkilerin yerine.

### currentPage

> The slide on screen, counted from nought. One past either end is the nearest slide. It is set to the slide a swipe ended on, and to the one a button, the dots, a key or the carousel itself asks for.
Ekrandaki slayt, sıfırdan sayılır. Uçlardan birinin ötesindeki değer en yakın slayttır. Bir kaydırmanın bittiği slayda ve bir düğmenin, noktaların, bir tuşun ya da carousel'in kendisinin istediği slayda ayarlanır.

### loop

> Whether the slides go round, the last on to the first.
Slaytların dönüp dönmediği: sonuncudan ilkine geçilir.

### page

> A slide, by its index.
Sıra numarasına göre bir slayt.

### pageCount

> How many slides there are.
Kaç slayt olduğu.

### style

> This carousel's own changes to the theme's `PantrixCarouselStyle`.
Bu carousel'in, temanın `PantrixCarouselStyle`'ında yaptığı değişiklikler.

### swipeEnabled

> Whether a swipe turns the slides. An introduction that goes on by its own button turns it off.
Kaydırmanın slaytları çevirip çevirmediği. Kendi düğmesiyle ilerleyen bir tanıtım bunu kapatır.

### tagKey

> The carousel's automation key: it is `Carousel_<tagKey>`, and its parts are named inside it: `Slides_view`, `Page_<index>`, `Control_previous`, `Control_next`, `Control_pause` and `Indicator_position`.
Carousel'in otomasyon anahtarı: carousel `Carousel_<tagKey>` olur ve parçaları onun içinde adlandırılır: `Slides_view`, `Page_<index>`, `Control_previous`, `Control_next`, `Control_pause` ve `Indicator_position`.

## PantrixCarouselStyle

> `PantrixCarousel`'s geometry and what it shows under its slides.
`PantrixCarousel`'in geometrisi ve slaytlarının altında ne gösterdiği.

> A style that sets what it is given of `pageSpacing`, `peek`, `indicatorSize`, `indicatorGap`, `indicatorSpacing`, `indicator`, `controls` and `placement`.
Şunlardan verilenleri belirleyen bir stil: `pageSpacing`, `peek`, `indicatorSize`, `indicatorGap`, `indicatorSpacing`, `indicator`, `controls` ve `placement`.

### pageSpacing

> The room between two slides.
İki slaydın arasındaki boşluk.

### peek

> How much room is kept at each side of the current slide, in which its neighbours show.
Ekrandaki slaydın iki yanında bırakılan ve komşularının göründüğü yer.

### indicatorSize

> How large a dot of the indicator is.
Göstergenin bir noktasının boyutu.

### indicatorGap

> The room between two dots.
İki noktanın arasındaki boşluk.

### indicatorSpacing

> The room between the slides and what is under them, or between what stands over the slides and their edges.
Slaytlarla altlarındakilerin ya da slaytların üstünde duranlarla onların kenarlarının arasındaki boşluk.

### indicator

> What says where the carousel is.
Carousel'in nerede olduğunu neyin söylediği.

### controls

> When the two buttons are shown.
İki düğmenin ne zaman gösterildiği.

### placement

> Whether those stand under the slides or over them.
Bunların slaytların altında mı, üstünde mi durduğu.

### scaled

> The rooms follow the density. A dot does not.
Boşluklar yoğunluğu izler. Nokta izlemez.

## PantrixCarouselIndicator

> What says where a carousel is, under its slides.
Bir carousel'in nerede olduğunu slaytlarının altında neyin söylediği.

### dots

> A dot for each slide, the current one in the brand's colour. More slides than a row of dots tells at a glance, more than ten, are counted instead.
Her slayt için bir nokta, ekrandaki slaydınki markanın renginde. Bir nokta dizisinin bir bakışta söyleyebileceğinden, yani ondan, çok slayt sayılır.

### count

> The slide's number and how many there are, as `3 / 12`.
Slaydın numarası ve kaç slayt olduğu, `3 / 12` gibi.

### none

> Nothing. The slides say where they are themselves, or what the caller puts beside them does.
Hiçbir şey. Slaytlar nerede olduklarını kendileri söyler ya da çağıranın yanlarına koyduğu şey söyler.

## PantrixCarouselControls

> When a carousel shows its two buttons, which turn it back a slide and on a slide.
Bir carousel'in, onu bir slayt geri ve bir slayt ileri çeviren iki düğmesini ne zaman gösterdiği.

### always

> Always.
Her zaman.

### withoutTouch

> While a pointer is over the carousel, on an iPad with a mouse or a trackpad, or the keyboard's focus is in it: with no swipe, the buttons are how the slides are turned.
Faresi ya da dokunma yüzeyi olan bir iPad'de imleç carousel'in üstündeyken, ya da klavyenin odağı içindeyken: kaydırma olmayınca slaytlar düğmelerle çevrilir.

### never

> Never: the slides are turned by a swipe, by the arrow keys, and by what the caller puts beside them.
Hiçbir zaman: slaytlar kaydırmayla, ok tuşlarıyla ve çağıranın yanlarına koyduğu şeyle çevrilir.

## PantrixCarouselPlacement

> Where what says where a carousel is, and its buttons, stand.
Bir carousel'in nerede olduğunu söyleyen şeyin ve düğmelerinin nerede durduğu.

### below

> Under the slides, in a row of their own.
Slaytların altında, kendi satırlarında.

### overlaid

> Over the slides, as on a gallery of pictures: the two buttons at the slides' sides, half way up, and what says where the carousel is at their foot. Each stands on a fill of the carousel's own and takes no room.
Slaytların üstünde, bir resim galerisindeki gibi: iki düğme slaytların yanlarında, yarı yükseklikte; carousel'in nerede olduğunu söyleyen de altlarında. Her biri carousel'in kendi dolgusunun üstünde durur ve yer kaplamaz.

## PantrixCarouselColors

> What a `PantrixCarousel` is painted with under its slides, for a carousel that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's. The slides are the caller's own.
Temanın renklerini almayan bir carousel için, bir `PantrixCarousel`'in slaytlarının altında boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır. Slaytlar çağıranındır.

> On a fill the current dot and the buttons are in what is written there, and the other dots in a share of it.
Bir dolgunun üstünde, ekrandaki slaydın noktası ve düğmeler orada yazılanın renginde, öteki noktalar onun bir payındadır.

> Colours that set what they are given of `indicator`, `indicatorTrack`, `control` and `overlay`.
Şunlardan verilenleri belirleyen renkler: `indicator`, `indicatorTrack`, `control` ve `overlay`.

### indicator

> The dot of the current slide: the primary role's `color`.
Ekrandaki slaydın noktası: birincil rolün `color`'ı.

### indicatorTrack

> The dots of the other slides: the theme's `borderStrong`.
Öteki slaytların noktaları: temanın `borderStrong`'u.

### control

> The buttons: the theme's `onSurface`.
Düğmeler: temanın `onSurface`'ı.

### overlay

> The fill behind the dots and behind each button where they stand over the slides: the theme's `onSurface`, thinned so that the slide shows through it. A role's colour brings the colour the theme pairs with it for what is written on it.
Slaytların üstünde dururlarken noktaların ve her düğmenin arkasındaki dolgu: temanın `onSurface`'ı, slayt içinden görünecek kadar saydamlaştırılmış. Bir rolün rengi, üstüne yazılan için temanın onunla eşlediği rengi getirir.
