## PantrixColors

> The colour roles a theme draws everything in: what a colour is for, and never what it looks like.
Bir temanın her şeyi çizdiği renk rolleri: bir rengin ne için olduğunu söylerler, neye benzediğini hiçbir zaman.

> A theme of an app's own starts from one of the two built-in sets and changes what is its own:
Bir uygulamanın kendi teması hazır iki setten biriyle başlar ve yalnızca kendine ait olanı değiştirir:

> Makes a set of every role: `primary`, `success`, `info`, `warning`, `danger` and `neutral`, the grounds `background` and `surface` with `onSurface`, the disabled pair `disabledContainer` and `disabledContent`, the texts `textPrimary`, `textSecondary`, `textDisabled` and `textInverse`, the lines `border`, `borderHover`, `borderStrong` and `divider`, the `focusRing`, the `scrim`, and the colours of a `chart`, at least one.
Her rolüyle bir set kurar: `primary`, `success`, `info`, `warning`, `danger` ve `neutral` rolleri; `onSurface` ile birlikte `background` ve `surface` zeminleri; devre dışı çifti `disabledContainer` ve `disabledContent`; `textPrimary`, `textSecondary`, `textDisabled` ve `textInverse` yazı renkleri; `border`, `borderHover`, `borderStrong` ve `divider` çizgileri; `focusRing`; `scrim`; ve en az bir renkle bir `chart`'ın renkleri.

### light

> Pantrix's own light colours: what a theme given no preset is drawn in while it is light.
Pantrix'in kendi açık renkleri: preset verilmeyen bir tema açıkken bunlarla çizilir.

### dark

> Pantrix's own dark colours: what a theme given no preset is drawn in while it is dark.
Pantrix'in kendi koyu renkleri: preset verilmeyen bir tema koyuyken bunlarla çizilir.

### primary

> The brand's role: the main action, and what is selected.
Markanın rolü: ana iş ve seçili olan.

### success

> The role for what went well: a completed step, a saved change.
İyi gidenin rolü: tamamlanan bir adım, kaydedilen bir değişiklik.

### info

> The role for neutral information: a hint, a notice.
Nötr bilginin rolü: bir ipucu, bir duyuru.

### warning

> The role for what needs attention before it becomes a problem.
Soruna dönüşmeden önce dikkat isteyenin rolü.

### danger

> The role for what went wrong or cannot be undone: an error, a destructive button.
Ters gidenin ya da geri alınamayanın rolü: bir hata, geri alınamayan işin düğmesi.

### neutral

> The role with no hue of its own, for what should not draw the eye.
Kendi rengi olmayan, göze batmaması gerekenin rolü.

### background

> The app's own backdrop, behind everything: what a scaffold fills.
Uygulamanın kendi arka zemini, her şeyin arkasında: bir scaffold'un doldurduğu zemin.

### surface

> A raised or grouped area: a card, a sheet, a dialog, a menu, a sidebar, a text field's box.
Öne çıkan ya da gruplanan bir alan: bir kart, bir sheet, bir dialog, bir menü, bir sidebar, bir metin alanının kutusu.

### onSurface

> What is drawn on the theme's own grounds, `background` and `surface` alike, that is not text: an icon nothing else gives a colour, the press drawn over a checkbox. A text there is `textPrimary`.
Temanın kendi zeminlerinde, `background`'da da `surface`'ta da, yazı olmayan her şeyin çizildiği renk: başka hiçbir şeyin renk vermediği bir ikon, bir checkbox'ın üstüne çizilen basış. Orada yazı `textPrimary`'dir.

### disabledContainer

> The fill of a control that cannot be used: a disabled button, a disabled switch's track.
Kullanılamayan bir kontrolün dolgusu: devre dışı bir düğme, devre dışı bir switch'in izi.

### disabledContent

> What is drawn on `disabledContainer`, and the marks and edges of anything disabled.
`disabledContainer`'ın üstüne çizilenler, ayrıca devre dışı olan her şeyin işaretleri ve kenarları.

### textPrimary

> The main text: what a text is drawn in on the theme's own grounds unless it is given a colour. On a fill a text takes the colour that reads on the fill.
Asıl metin: kendisine renk verilmeyen bir yazının temanın kendi zeminlerinde yazıldığı renk. Bir dolgunun üstündeki yazı, o dolguda okunan rengi alır.

### textSecondary

> Text of less weight: supporting text, a divider's label.
Daha az ağırlıklı metin: yardım metni, bir ayırıcı çizginin etiketi.

### textDisabled

> The text of what cannot be used, where it stands on no fill: the label of a disabled checkbox, a disabled link.
Kullanılamayanın metni, bir dolgunun üstünde durmadığı yerde: devre dışı bir checkbox'ın etiketi, devre dışı bir bağlantı.

### textInverse

> Text on a fill of the theme's opposite tone: white in the default light theme, all but black in the dark.
Temanın tersi tonda bir dolgunun üstündeki yazı: varsayılan açık temada beyaz, koyuda neredeyse siyah.

### border

> The edge of a box that holds what says what it is: a text field, a chip. A soft line by design, below the 3:1 that WCAG 1.4.11 asks of an edge that alone marks a control; a product that has to meet it gives a stronger colour here.
Ne olduğunu içindekinin söylediği bir kutunun kenarı: bir metin alanı, bir chip. Bilerek yumuşak bir çizgidir ve WCAG 1.4.11'in bir kontrolü tek başına belli eden kenardan istediği 3:1'in altındadır; bunu karşılaması gereken bir ürün burada daha güçlü bir renk verir.

### borderHover

> That edge under a pointer: a notch stronger than `border`.
O kenarın imlecin altındaki hâli: `border`'dan bir basamak güçlü.

### borderStrong

> The mark of a control that is nothing but its mark: a checkbox's box, a radio button's ring, a switch that is off. At 3:1 against what it stands on, so that the control is seen before it is chosen.
Yalnızca işaretinden ibaret bir kontrolün işareti: bir checkbox'ın kutusu, bir radio button'ın halkası, kapalı bir switch. Durduğu zemine karşı 3:1'dir: kontrol seçilmeden önce de görünür.

### divider

> A line between items or sections, lighter than `border`: it separates, and marks no control's edge.
Öğelerin ya da bölümlerin arasındaki çizgi, `border`'dan açık: ayırır, bir kontrolün kenarını belli etmez.

### focusRing

> The ring around what has keyboard focus.
Klavye odağındakinin çevresindeki halka.

### scrim

> The dimming laid over the app behind a modal: a dialog, a sheet, a drawer.
Bir modalın arkasında uygulamanın üstüne serilen karartma: bir dialog'un, bir sheet'in, bir çekmecenin arkasında.

### chart

> The colours a chart draws its series in, in the order it hands them out.
Bir grafiğin serilerini çizdiği renkler, onları dağıttığı sırayla.

> They say nothing of what a series is, as a role does: a series that went wrong is drawn in `danger`, by its own colour. The default sets have ten, each at 3:1 against the set's grounds, in an order that keeps those next to each other apart for every kind of colour vision.
Bir rolün yaptığı gibi serinin ne olduğunu söylemezler: ters giden bir seri, kendi rengi olarak `danger` ile çizilir. Varsayılan setlerde on renk vardır; her biri setin zeminlerine karşı 3:1'dedir ve sıraları, yan yana gelenleri her tür renk görüşü için ayrı tutar.

### chartColor

> The colour of a chart's series: the colours of `chart` in their order, and from the first again past the last.
Bir grafiğin serisinin rengi: `chart`'ın renkleri sırasıyla, sonuncudan sonra yine ilkinden.

### chartColor index

> The series' place, counted from nought.
Serinin yeri, sıfırdan sayılarak.

### roles

> Every role of the set, in the order they are declared.
Setin her rolü, bildirildikleri sırayla.

### contentColor

> The one colour that whatever is drawn on a fill takes: a role's `onColor` on its colour and its `onContainer` on its container.
Bir dolgunun üstüne çizilen her şeyin aldığı tek renk: bir rolün renginin üstünde o rolün `onColor`'ı, container'ının üstünde `onContainer`'ı.

> It is nil where the set has no one colour for it: on its own grounds, where a text and an icon each have a colour of their own, and on a colour the set does not have. It goes by the colour alone, and a theme may use one colour twice, so the disabled pair is looked at after every role; `onSurface` used as a fill, as a tooltip is filled, takes `textInverse`.
Setin bunun için tek bir rengi olmadığı yerde nil'dir: yazının ve ikonun ayrı ayrı renkleri olan kendi zeminlerinde ve sette olmayan bir renkte. Yalnızca renge bakar; bir tema aynı rengi iki kez kullanabileceği için devre dışı çiftine bütün rollerden sonra bakılır. Dolgu olarak kullanılan `onSurface`, bir tooltip'in dolgusu gibi, `textInverse`'ü alır.

### contentColor container

> The fill.
Dolgu.

### contentColor

> The colour to draw on a fill a component was given, where it was given none for what is drawn on it.
Dolgusu verilen ama o dolgunun üstüne çizilenin rengi verilmeyen bir bileşende, orada kullanılacak renk.

> A caller that fills a chip with a role's colour and says no more means the role's content with it. On the set's background or its surface what a component draws is written as a text is there. A fill the set does not have says nothing of what reads on it, and its content is the caller's to give.
Bir chip'i bir rolün rengiyle dolduran ve başka bir şey söylemeyen çağıran, içeriği için de o rolü kastetmiştir. Setin arka zemininde ya da yüzeyinde bileşenin çizdiği, oradaki bir yazı gibi yazılır. Sette olmayan bir dolgu, üstünde neyin okunduğunu söylemez; içeriğinin rengini çağıran verir.

### contentColor given

> The fill the caller gave, or nil where it gave none.
Çağıranın verdiği dolgu; vermediyse nil.

### contentColor otherwise

> What the component draws on its usual fill, and on a fill this set has no pair for.
Bileşenin alışılmış dolgusunun ve bu sette eşi olmayan bir dolgunun üstüne çizdiği renk.

### contentColor usual

> The fill the component has without being given one. Given again, it changes nothing.
Bileşenin, dolgu verilmediğindeki dolgusu. Aynısının verilmesi bir şey değiştirmez.

## PantrixColor

> One colour role: the colour at full strength, a softer container of the same hue, and what is drawn on each.
Tek bir renk rolü: tam gücüyle renk, aynı rengin daha yumuşak bir container'ı ve her birinin üstüne çizilen.

### color

> The role at full strength.
Rolün tam gücü.

### container

> The role softened.
Rolün yumuşağı.

### onColor

> What is drawn on it.
Rolün tam gücünün üstüne çizilen.

### onContainer

> What is drawn on that.
Rolün yumuşağının üstüne çizilen.

### buttonColors

> A button's prominences, drawn from this role instead of from `primary`: "Mark as paid" in `success`, "Retry" in `warning`. A button that deletes something is still a `destructive` one: a variant is what the button is, and this is only what it is painted with.
Bir düğmenin öne çıkma dereceleri, `primary` yerine bu rolden çizilmiş olarak: `success` rolünde "Ödendi olarak işaretle", `warning` rolünde "Yeniden dene". Bir şeyi silen düğme yine `destructive` olandır: varyant düğmenin ne olduğudur, bu ise yalnızca neyle boyandığı.

### buttonColors variant

> The prominence the colours are for.
Renklerin hangi öne çıkma derecesi için olduğu.

### color

> The role at full strength: a solid button's fill.
Rolün tam gücü: dolu bir düğmenin dolgusu.

### onColor

> Text and icons on `color`.
`color` üstündeki yazı ve ikonlar.

### container

> The role softened: a soft button's fill, a tinted area.
Rolün yumuşağı: yumuşak bir düğmenin dolgusu, renklendirilmiş bir alan.

### onContainer

> Text and icons on `container`.
`container` üstündeki yazı ve ikonlar.

## EnvironmentValues.pantrixContentColor

> The colour that reads on the fill a view stands on, or nil on the theme's own grounds, where each component draws in its own default.
Bir görünümün üstünde durduğu dolguda okunan renk; her bileşenin kendi varsayılanıyla çizildiği temanın kendi zeminlerinde nil.

> A container that is filled sets it for what it holds, as a card of the brand's colour does: `.environment(\.pantrixContentColor, theme.colors.contentColor(for: fill))`.
Dolgusu olan bir kapsayıcı, markanın rengindeki bir kart gibi, onu içindekiler için verir: `.environment(\.pantrixContentColor, theme.colors.contentColor(for: fill))`.

## PantrixPalette

> The raw colour scales the colour sets are drawn from, each hue in eleven steps.
Renk setlerinin seçildiği ham renk skalaları, her renk on bir basamakta.

> A set's roles pick their shades from here. A component reads the roles, `theme.colors.primary`, and never these: a brand changes a role, and a shade is the same in every theme.
Bir setin rolleri basamaklarını buradan seçer. Bir bileşen rolleri okur, `theme.colors.primary`, bunları hiçbir zaman: bir marka bir rolü değiştirir, bir basamak ise her temada aynıdır.

### slate

> Cool grey with a blue cast: the default neutral, and the surfaces, text and lines.
Maviye çalan soğuk bir gri: varsayılan neutral rengi, ayrıca yüzeyler, yazı ve çizgiler.

### zinc

> Neutral grey with a faint warm cast; no role takes it by default.
Hafifçe sıcağa çalan nötr bir gri; varsayılan olarak hiçbir rol onu almaz.

### neutral

> Pure achromatic grey; no role takes it by default.
Renksiz, saf gri; varsayılan olarak hiçbir rol onu almaz.

### red

> The default danger.
Varsayılan danger rengi.

### orange

> Between red and amber: the chart's second colour.
Kırmızı ile kehribar arasında: grafiğin ikinci rengi.

### amber

> The default warning.
Varsayılan warning rengi.

### yellow

> Lighter than amber. No role and no chart colour takes it by default.
Kehribardan açık. Varsayılan olarak hiçbir rol ve hiçbir grafik rengi onu almaz.

### green

> The default success.
Varsayılan success rengi.

### emerald

> A green with a blue cast: the chart's third colour.
Maviye çalan bir yeşil: grafiğin üçüncü rengi.

### teal

> Between emerald and cyan: a chart colour.
Zümrüt ile camgöbeği arasında: bir grafik rengi.

### cyan

> The default info.
Varsayılan info rengi.

### sky

> Between cyan and blue: the chart's last colour.
Camgöbeği ile mavi arasında: grafiğin son rengi.

### blue

> The default primary and focus ring.
Varsayılan primary rengi ve odak halkası.

### indigo

> A deep blue with a violet cast: a chart colour.
Menekşeye çalan koyu bir mavi: bir grafik rengi.

### violet

> A blue purple. No role and no chart colour takes it by default.
Mavimsi bir mor. Varsayılan olarak hiçbir rol ve hiçbir grafik rengi onu almaz.

### purple

> Between violet and pink. No role and no chart colour takes it by default.
Menekşe ile pembe arasında. Varsayılan olarak hiçbir rol ve hiçbir grafik rengi onu almaz.

### pink

> A chart colour.
Bir grafik rengi.

### rose

> A pink red: a chart colour.
Pembe bir kırmızı: bir grafik rengi.

### all

> Every scale by its name, for a catalogue of colours.
Her skala, adıyla: bir renk kataloğu için.

## PantrixColorScale

> One hue in eleven steps, from all but white to all but black.
On bir basamakta tek bir renk, neredeyse beyazdan neredeyse siyaha.

> In the default themes a role's colour is its 600 or 700 in the light theme and its 400 in the dark, and its container its 100 in the light theme and its 900 in the dark, Slate's 800 for `neutral`.
Varsayılan temalarda bir rolün rengi açık temada skalasının 600'ü ya da 700'ü, koyuda 400'üdür; container'ı açık temada 100'ü, koyuda 900'ü, `neutral` için Slate'in 800'üdür.

> Makes a scale of a hue of an app's own, from its lightest step, `shade50`, through `shade100`, `shade200`, `shade300`, `shade400`, `shade500`, `shade600`, `shade700`, `shade800` and `shade900` to its darkest, `shade950`.
Bir uygulamanın kendi renginden bir skala kurar: en açık basamağı `shade50`'den başlayıp `shade100`, `shade200`, `shade300`, `shade400`, `shade500`, `shade600`, `shade700`, `shade800` ve `shade900` üzerinden en koyusuna, `shade950`'ye.

### shade50

> The lightest step, all but white.
En açık basamak, neredeyse beyaz.

### shade100

> A pale tint.
Soluk bir ton.

### shade200

> A light tint.
Açık bir ton.

### shade300

> The last of the light tints.
Açık tonların sonuncusu.

### shade400

> A light middle step.
Açık bir orta basamak.

### shade500

> The middle of the scale.
Skalanın ortası.

### shade600

> A dark middle step.
Koyu bir orta basamak.

### shade700

> A dark step.
Koyu bir basamak.

### shade800

> A deeper step.
Daha koyu bir basamak.

### shade900

> A deep step, near the end of the scale.
Skalanın sonuna yakın, derin bir basamak.

### shade950

> The darkest step, all but black.
En koyu basamak, neredeyse siyah.
