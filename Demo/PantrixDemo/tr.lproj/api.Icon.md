## PantrixIcon

> An icon in one colour: the one it is given, or else the content colour of where it sits, such as a button's label colour, or else the theme's `onSurface`.
Tek renkte bir ikon: kendisine verilen renkte; verilmezse durduğu yerin içerik renginde, bir düğmenin etiketinin rengi gibi; o da yoksa temanın `onSurface`'inde.

### accessibilityLabel

> What a screen reader calls the icon, or nil where a label beside it already says what it means, which hides it from them.
Ekran okuyucunun ikona verdiği ad; yanındaki bir etiketin ne anlama geldiğini zaten söylediği yerde nil, bu da ikonu ondan gizler.

### icon

> The icon's picture, such as `.check`.
İkonun resmi, `.check` gibi.

### size

> The icon's width and height: the theme's `PantrixIconStyle` unless given.
İkonun genişliği ve yüksekliği: verilmezse temanın `PantrixIconStyle`'ındaki.

### tagKey

> The icon's automation key: the icon is `Icon_<tagKey>`. Without one it has no tag.
İkonun otomasyon anahtarı: ikon `Icon_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### tint

> The icon's colour, or nil for the content colour of where it sits.
İkonun rengi; durduğu yerin içerik rengi için nil.

> Makes an icon of an app's own picture or a symbol of Apple's, `Image(systemName: "bolt")`. It is tinted whole, so a shape of one colour on a clear ground. A picture in its own colours is a `PantrixImage`.
Bir uygulamanın kendi resminden ya da Apple'ın bir simgesinden, `Image(systemName: "bolt")`, bir ikon kurar. Tamamı boyanır; bu yüzden saydam zeminde tek renkli bir şekil olmalıdır. Kendi renklerindeki bir resim `PantrixImage`'dır.

### image

> The icon's picture.
İkonun resmi.

### size

> The icon's width and height, whatever the picture's own: the theme's `PantrixIconStyle` unless given.
Resmin kendi boyutu ne olursa olsun, ikonun genişliği ve yüksekliği: verilmezse temanın `PantrixIconStyle`'ındaki.

## PantrixVector

> An icon as lines on a grid of 24 units, drawn in one colour.
24 birimlik bir ızgarada çizgilerden oluşan, tek renkle çizilen bir ikon.

> It is a `Shape` whose fill is the icon: `PantrixVector.check.fill(theme.colors.onSurface)`. The lines are two units thick and round at their ends and corners, the geometry most icon sets use, so an app's own icons sit beside these without looking a different weight.
Dolgusu ikonun kendisi olan bir `Shape`'tir: `PantrixVector.check.fill(theme.colors.onSurface)`. Çizgiler iki birim kalınlığında, uçları ve köşeleri yuvarlaktır. Çoğu ikon setinin kullandığı geometri budur: bir uygulamanın kendi ikonları bunların yanında farklı bir ağırlıkta görünmeden durur.

> An icon of the app's own, in the words an SVG draws it with: what stands in the `d` of its paths, on a grid of 24 units. The icons of a set that is drawn with lines two units thick look at home beside the library's.
Uygulamanın kendi ikonu, bir SVG'nin onu çizdiği sözlerle: yollarının `d`'sinde duran, 24 birimlik bir ızgarada. İki birim kalınlığında çizgilerle çizilen bir setin ikonları kütüphaneninkilerin yanında yadırganmaz.

### fills

> The paths that are filled.
Doldurulan yollar.

### isMirrored

> Whether it points back or forward, and turns round in a language written from the right.
Geriyi ya da ileriyi gösterip göstermediği; gösteriyorsa sağdan yazılan bir dilde ters döner.

### lines

> The paths that are drawn as lines, two units thick and round at their ends.
Çizgi olarak çizilen yollar, iki birim kalınlığında ve uçları yuvarlak.

### name

> What the icon is, as an inspector names it.
İkonun ne olduğu, bir inceleyicinin adlandırdığı gibi.

### check

> Confirmation. Symmetrical in meaning, so it never mirrors.
Onay. Anlamı simetriktir, bu yüzden hiç aynalanmaz.

### close

> Closing or dismissing: a dialog, a sheet, a chip.
Kapatmak ya da kaldırmak: bir dialog'u, bir sheet'i, bir çipi.

### chevronDown

> What opens below: a select's or an accordion's chevron. Never mirrors.
Aşağıya açılan: bir select'in ya da bir accordion'ın oku. Hiç aynalanmaz.

### chevronForward

> Points along the reading direction, so it mirrors in RTL.
Okuma yönünü gösterir, bu yüzden sağdan sola düzende aynalanır.

### chevronBack

> Points against the reading direction, so it mirrors in RTL: a pagination's previous page.
Okuma yönünün tersini gösterir, bu yüzden sağdan sola düzende aynalanır: bir sayfalamanın önceki sayfası.

### firstPage

> Back to where a row of pages starts: `chevronBack` against a bar, a pagination's first page. Mirrors in RTL.
Bir sayfa satırının başladığı yere geri: bir çizgiye dayanmış `chevronBack`, bir sayfalamanın ilk sayfası. Sağdan sola düzende aynalanır.

### lastPage

> On to where a row of pages ends: `chevronForward` against a bar, a pagination's last page. Mirrors in RTL.
Bir sayfa satırının bittiği yere ileri: bir çizgiye dayanmış `chevronForward`, bir sayfalamanın son sayfası. Sağdan sola düzende aynalanır.

### arrowBack

> Back to the previous screen, by an arrow and not by the chevron iOS draws; mirrors in RTL.
Önceki ekrana dönüş, iOS'un çizdiği chevron'la değil bir okla; sağdan sola düzende aynalanır.

### arrowForward

> On to what comes next, as `arrowBack` returns: the arrow between a range's two ends. Mirrors in RTL.
Sıradakine ilerleyiş, `arrowBack` nasıl geri dönüyorsa: bir aralığın iki ucu arasındaki ok. Sağdan sola düzende aynalanır.

### calendar

> A page of a calendar: a date picker's field. Never mirrors.
Bir takvim yaprağı: bir tarih seçicinin alanı. Hiç aynalanmaz.

### clock

> A clock's face, its hands at the hour and a little past it: a time picker's field. A clock turns the same way in every language, so it never mirrors.
Bir saatin kadranı, kolları saat başında ve biraz ötesinde: bir saat seçicinin alanı. Saat her dilde aynı yöne döner, bu yüzden hiç aynalanmaz.

### refresh

> Doing it again: a three-quarter turn, clockwise from the right and around to its head at the top right. A turn to the right reads the same in every language, so it never mirrors.
Yeniden yapmak: dörtte üçlük bir dönüş, sağdan başlayıp saat yönünde döner ve sağ üstteki ok ucuna varır. Sağa doğru bir dönüş her dilde aynı okunur, bu yüzden hiç aynalanmaz.

### zoomOut

> Showing more: a lens with a minus in it, which widens a range. A lens is held the same way in every language, so it never mirrors.
Daha fazlasını göstermek: içinde eksi olan bir mercek, bir aralığı genişletir. Mercek her dilde aynı şekilde tutulur, bu yüzden hiç aynalanmaz.

### zoomIn

> Showing less: `zoomOut`'s lens with a plus, which narrows the range. Never mirrors.
Daha azını göstermek: `zoomOut`'un merceği, içinde artıyla; aralığı daraltır. Hiç aynalanmaz.

### fitScreen

> Showing all of something at once, as large as it fits: four corners round a frame, as a view that fits what it holds closes in on it. Never mirrors.
Bir şeyin hepsini bir arada, sığdığı kadar büyük göstermek: bir çerçevenin çevresinde dört köşe, içindekini kendine sığdıran bir görünümün onun üstüne kapanması gibi. Hiç aynalanmaz.

### moreHorizontal

> Something folded away: the pages a breadcrumb trail or a pagination leaves out. Never mirrors.
Katlanıp gizlenen bir şey: bir breadcrumb izinin ya da bir sayfalamanın göstermediği sayfalar. Hiç aynalanmaz.

### minus

> Indeterminate or partly selected.
Belirsiz ya da kısmen seçili.

### menu

> The menu a drawer opens: three lines, the mark every platform uses for it.
Bir çekmecenin açtığı menü: üç çizgi, her platformun bunun için kullandığı işaret.

### plus

> Add. `minus`'s line with the upright it is missing.
Ekle. `minus`'un çizgisi ve onda eksik olan dikey çizgi.

### info

> Information: an "i" in a circle, its dot at the top, the mark `error` turns upside down.
Bilgi: daire içinde bir "i", noktası üstte; `error`'ın baş aşağı çevirdiği işaret.

### success

> Success: a tick in a circle.
Başarı: daire içinde bir onay işareti.

### warning

> Warning: an exclamation mark in a triangle, the one status icon with a different outline.
Uyarı: üçgen içinde bir ünlem işareti; dış çizgisi farklı olan tek durum ikonu.

### error

> Error: an exclamation mark in a circle, its dot at the bottom.
Hata: daire içinde bir ünlem işareti, noktası altta.

### inbox

> A tray with a notch in its rim: an inbox.
Kenarında çentik olan bir tepsi: gelen kutusu.

### star

> A five-pointed star: something marked as a favourite.
Beş köşeli bir yıldız: favori olarak işaretlenmiş bir şey.

### folder

> A folder.
Bir klasör.

### person

> A head and shoulders: a person, an account.
Bir baş ve omuzlar: bir kişi, bir hesap.

### search

> A lens and its handle: a search. A lens is held the same way in every language, so it never mirrors.
Bir mercek ve sapı: arama. Mercek her dilde aynı şekilde tutulur, bu yüzden hiç aynalanmaz.

### download

> An arrow down onto a line: taking something out of the app as a file. Never mirrors.
Bir çizginin üstüne inen bir ok: bir şeyi uygulamadan dosya olarak çıkarmak. Hiç aynalanmaz.

### upload

> An arrow up from a line: taking a file into the app. Never mirrors.
Bir çizgiden yukarı çıkan bir ok: uygulamaya bir dosya almak. Hiç aynalanmaz.

### file

> A sheet with its upper corner folded: a file. The fold is at the upper right in every language, as a page's is in a file manager, so it never mirrors.
Üst köşesi kıvrık bir sayfa: bir dosya. Kıvrım, bir dosya yöneticisindeki sayfanınki gibi her dilde sağ üsttedir, bu yüzden hiç aynalanmaz.

### copy

> Two sheets, one behind the other: copying, of a code block or of a link. The sheet behind shows at the upper left in every language, so it never mirrors.
Arka arkaya iki sayfa: bir kod bloğunu ya da bir bağlantıyı kopyalamak. Arkadaki sayfa her dilde sol üstte görünür, bu yüzden hiç aynalanmaz.

### eye

> An eye: showing what is hidden, the text of a secure text field. It is the same eye in every language.
Bir göz: gizli olanı, bir güvenli metin alanının metnini göstermek. Her dilde aynı gözdür.

### eyeOff

> `eye` with a line through it: hiding the text again. The eye stops short of the line on either side, so that the line is read as one drawn across the eye and not as part of it.
Üstünden bir çizgi geçen `eye`: metni yeniden gizlemek. Göz iki yanda da çizgiye varmadan biter; böylece çizgi gözün bir parçası gibi değil, gözün üstüne çekilmiş gibi okunur.

### pause

> Two upright bars: stopping what moves by itself for a while.
İki dikey çubuk: kendiliğinden hareket edeni bir süreliğine durdurmak.

### play

> A triangle that points to the right: letting what was stopped move again. A player's button points the same way in every language, so it never mirrors.
Sağı gösteren bir üçgen: durdurulanı yeniden hareket ettirmek. Bir oynatıcının düğmesi her dilde aynı yönü gösterir, bu yüzden hiç aynalanmaz.

### image

> A picture in a frame, a sun over a hill: an image, or a value that is one, as a picture's address in a document. It is the same picture in every language, so it never mirrors.
Çerçeve içinde bir resim, bir tepenin üstünde bir güneş: bir görsel, ya da görsel olan bir değer, bir belgedeki bir resmin adresi gibi. Her dilde aynı resimdir, bu yüzden hiç aynalanmaz.

### externalLink

> An arrow out of the upper corner of a box: a link that opens outside the app, in a browser or another app. It points to the upper right in every language, as a link's mark does on a page, so it never mirrors.
Bir kutunun üst köşesinden çıkan bir ok: uygulamanın dışında, bir tarayıcıda ya da başka bir uygulamada açılan bir bağlantı. Bir sayfadaki bağlantının işareti gibi her dilde sağ üstü gösterir, bu yüzden hiç aynalanmaz.

### chevronUp

> The previous of a list read from the top: a search's previous match, a list scrolled up. Never mirrors.
Yukarıdan okunan bir listenin öncekisi: bir aramanın önceki eşleşmesi, yukarı kaydırılan bir liste. Hiç aynalanmaz.

### code

> What is written in a language: code, a format, a type. Code reads from the left everywhere: it never mirrors.
Bir dilde yazılan: kod, bir biçim, bir tip. Kod her yerde soldan okunur: hiç aynalanmaz.

### settings

> An app's settings: a wheel with eight teeth round a hole.
Bir uygulamanın ayarları: bir deliğin çevresinde sekiz dişli bir çark.

### sun

> A light appearance: a sun with eight rays.
Açık görünüm: sekiz ışınlı bir güneş.

### moon

> A dark appearance: a crescent.
Koyu görünüm: bir hilal.

### clipboard

> A paste from the clipboard: a board, and the clip at its top.
Panodan yapıştırma: bir pano ve tepesindeki kıskaç.

### history

> What was opened or done before: a clock's hands in a face whose edge turns back, against the clock, to an arrow's head at its upper left. It never mirrors: a clock turns one way in every language.
Önceden açılan ya da yapılan: kenarı saatin tersine, sol üstündeki bir okun ucuna dönen bir kadranda saatin kolları. Hiç aynalanmaz: saat her dilde aynı yöne döner.

### delete

> Throwing away: a bin, its lid and its handle.
Atmak: bir çöp kutusu, kapağı ve tutamağı.

### share

> Sending to another app or person: three points, the first joined to the other two. Never mirrors.
Başka bir uygulamaya ya da kişiye göndermek: üç nokta, ilki öteki ikisine bağlı. Hiç aynalanmaz.

### home

> A house: where an app starts.
Bir ev: bir uygulamanın başladığı yer.

### homeFilled

> `home` filled, its door left open: the destination an app is at.
`home`, dolu, kapısı açık bırakılmış: uygulamanın bulunduğu hedef.

### bell

> A bell: what the app has to tell, its notifications.
Bir zil: uygulamanın söyleyecekleri, bildirimleri.

### bellFilled

> `bell` filled: the destination an app is at.
`bell`, dolu: uygulamanın bulunduğu hedef.

### grid

> Four squares: everything there is, side by side.
Dört kare: olan her şey, yan yana.

### gridFilled

> `grid` filled: the destination an app is at.
`grid`, dolu: uygulamanın bulunduğu hedef.

### inboxFilled

> `inbox` with its tray filled: the destination an app is at.
`inbox`, tepsisi dolu: uygulamanın bulunduğu hedef.

### starFilled

> `star` filled: what is marked already, or the destination an app is at.
`star`, dolu: zaten işaretlenmiş olan, ya da uygulamanın bulunduğu hedef.

### folderFilled

> `folder` filled: the destination an app is at.
`folder`, dolu: uygulamanın bulunduğu hedef.

### personFilled

> `person` filled: the destination an app is at.
`person`, dolu: uygulamanın bulunduğu hedef.

### calendarFilled

> `calendar` with its days filled: the destination an app is at.
`calendar`, günleri dolu: uygulamanın bulunduğu hedef.

### settingsFilled

> `settings` filled, its hole left open: the destination an app is at.
`settings`, dolu, deliği açık bırakılmış: uygulamanın bulunduğu hedef.

### all

> Every icon of this set, in the order it is documented: for a gallery, a picker or a test.
Bu setin her ikonu, belgelendikleri sırayla: bir galeri, bir seçici ya da bir test için.

### isMirrored

> Whether the icon points back or forward, and turns round in a language written from the right.
İkonun geriyi ya da ileriyi gösterip göstermediği; gösteriyorsa sağdan yazılan bir dilde ters döner.

### layoutDirectionBehavior

> Turns an icon that points back or forward round in a language written from the right, and leaves every other one.
Geriyi ya da ileriyi gösteren bir ikonu sağdan yazılan bir dilde ters çevirir, ötekileri olduğu gibi bırakır.

### path

> The icon's outline in a square of a rectangle, in its middle.
İkonun dış çizgisi, bir dikdörtgenin ortasındaki bir karede.

### name

> What the icon is, as an inspector names it: `check`.
İkonun ne olduğu, bir denetleyicinin ona verdiği adla: `check`.

## PantrixIconStyle

> `PantrixIcon`'s geometry.
`PantrixIcon`'ın geometrisi.

> A style that sets the icon's `size`, or leaves it.
İkonun `size`'ını ayarlayan ya da olduğu gibi bırakan bir stil.

### size

> The icon's width and height: the icon size scale's `xl`, 24 points on Pantrix's own, unless a brand or a theme sets another.
İkonun genişliği ve yüksekliği: bir marka ya da bir tema başkasını vermedikçe ikon boyutu ölçeğinin `xl`'i, Pantrix'in kendi ölçeğinde 24 punto.

### scaled

> Nothing here is air: an icon is as large at any density.
Burada hava yoktur: bir ikon her yoğunlukta aynı büyüklüktedir.
