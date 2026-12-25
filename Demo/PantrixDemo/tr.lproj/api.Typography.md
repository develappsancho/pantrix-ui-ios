## PantrixTypography

> Nine type roles: eight from the largest to the smallest, and `code` beside them, a label's size in a monospaced family.
Dokuz yazı rolü: büyükten küçüğe sekizi ve yanlarında `code`: bir etiketin boyutunda, eş aralıklı bir ailede.

> `display > headline > title > callout > body > label > footnote > caption`
`display > headline > title > callout > body > label > footnote > caption`

> Makes a scale of its nine roles: `display`, `headline`, `title`, `callout`, `body`, `label`, `footnote`, `caption` and `code`.
Dokuz rolüyle bir ölçek kurar: `display`, `headline`, `title`, `callout`, `body`, `label`, `footnote`, `caption` ve `code`.

> Pantrix's type scale in families of an app's own: the scale's sizes and weights, in another face.
Pantrix'in yazı ölçeği, bir uygulamanın kendi aileleriyle: ölçeğin boyutları ve ağırlıkları, başka bir yazı tipinde.

### codeFamily

> What `code` is set in: the system's monospaced face unless given.
`code`'un yazıldığı aile: verilmezse sistemin eş aralıklı yazı tipi.

### family

> What every role is set in but the ones below.
Aşağıdakiler dışında her rolün yazıldığı aile.

### headingFamily

> What `display`, `headline` and `title` are set in: `family` unless given.
`display`, `headline` ve `title`'ın yazıldığı aile: verilmezse `family`.

> Pantrix's type scale in a typeface of an app's own, and its `code` in another where one is given.
Pantrix'in yazı ölçeği, bir uygulamanın kendi yazı tipiyle; bir başkası verilirse `code`'u onunla.

### typeface

> What every role but `code` is set in.
`code` dışında her rolün yazıldığı yazı tipi.

### display

> Page title. Typically one a screen.
Sayfa başlığı. Çoğunlukla ekranda bir tane olur.

### headline

> Section heading.
Bölüm başlığı.

### title

> Card, panel or dialog title.
Kart, panel ya da dialog başlığı.

### callout

> Emphasised body: a lead paragraph, an empty state's description.
Öne çıkan gövde: bir giriş paragrafı, boş bir ekranın açıklaması.

### label

> Control label: button, navigation item, form field label, tab. The base text, which a text given no style is set in.
Kontrol etiketi: düğme, gezinme öğesi, form alanının etiketi, sekme. Temel yazı budur: kendisine stil verilmeyen bir metin bununla yazılır.

### footnote

> Supporting text: a form's help, an error's explanation.
Yardım metni: bir formun yardım metni, bir hatanın açıklaması.

### caption

> Metadata: a timestamp, a counter, a table cell's detail.
Üst veri: bir zaman, bir sayaç, bir tablo hücresinin ayrıntısı.

### code

> Text that is an identity: a code block's lines, a JSON view, an event's name.
Kimlik taşıyan metin: bir kod bloğunun satırları, bir JSON görünümü, bir olayın adı.

### standard

> Pantrix's type scale in its own face, Plus Jakarta Sans.
Pantrix'in yazı ölçeği, kendi yazı tipi Plus Jakarta Sans ile.

### subscript

> The style of a role on this scale.
Bu ölçekte bir rolün stili.

### subscript role

> The role.
Rol.

### body

> Body text: a paragraph, a description, what a field is typed in.
Gövde metni: bir paragraf, bir açıklama, bir alana yazılan.

## PantrixTextStyle

> All that a text is set in: its family, weight, size, the height of its lines, the space between its letters and its colour.
Bir metnin nasıl yazıldığının tamamı: ailesi, ağırlığı, boyutu, satırlarının yüksekliği, harflerinin arası ve rengi.

> SwiftUI's `Font` has no line height and no spacing, and cannot be asked what it is. What a style leaves out, it takes from the one around it: `PantrixTextStyle(weight: .semibold)` makes the text heavier and keeps its size.
SwiftUI'ın `Font`'unun ne satır yüksekliği ne harf aralığı vardır ve ona ne olduğu sorulamaz. Bir stil vermediğini çevresindekinden alır: `PantrixTextStyle(weight: .semibold)` metni kalınlaştırır ve boyutunu korur.

### font(for:)

> The style's font at the size a reader has chosen, for a part of an `AttributedString`, which takes a font and no style: an order number set in the family of `code` in the middle of a sentence.
Stilin, okuyanın seçtiği boyuttaki fontu; stil değil font alan bir `AttributedString`'in bir parçası için: bir cümlenin ortasında `code`'un ailesiyle yazılan bir sipariş numarası.

> The height of the lines and the space between the letters stay those of the text around.
Satırların yüksekliği ve harflerin arası çevredeki metninki olarak kalır.

> How large the reader has set the text of the device, as SwiftUI's `dynamicTypeSize` tells it.
Okuyanın cihazın yazısını ne kadar büyüttüğü, SwiftUI'ın `dynamicTypeSize`'ının söylediği gibi.

### color

> The colour of the letters.
Harflerin rengi.

### family

> The family the text is set in.
Metnin yazıldığı aile.

### isItalic

> Whether the letters are slanted.
Harflerin eğik olup olmadığı.

### letterSpacing

> The space added between the letters.
Harflerin arasına eklenen boşluk.

### lineHeight

> The height of each line.
Her satırın yüksekliği.

### size

> The size of the letters.
Harflerin boyutu.

### weight

> How heavy the letters are.
Harflerin ne kadar kalın olduğu.

### size

> The size of the letters, in points, before the reader's own type size makes it larger or smaller.
Harflerin punto olarak boyutu; okuyucunun kendi yazı boyutu onu büyütmeden ya da küçültmeden önceki hâliyle.

### lineHeight

> The height of each line, in points, which follows the reader's type size as the letters do.
Her satırın punto olarak yüksekliği; harfler gibi o da okuyucunun yazı boyutunu izler.

### letterSpacing

> The space added between the letters, in points, or taken from it where it is negative.
Harflerin arasına eklenen boşluk, punto olarak; negatifse aralarından eksiltilen.

### merged

> This style with everything another one sets taken from that one.
Bu stil, bir başkasının verdiği her şey ondan alınmış olarak.

### merged other

> The style on top, or nil for none.
Üstteki stil; hiçbiri için nil.

## PantrixTypeRole

> A role of the type scale, by its job: what a component's style names where it says which type a text of it is set in, without holding a typeface.
Yazı ölçeğinin bir rolü, işine göre: bir bileşenin stili, bir yazısının hangi rolde yazıldığını bir yazı tipi tutmadan bununla söyler.

### display

> The scale's `display`.
Ölçeğin `display`'i.

### headline

> The scale's `headline`.
Ölçeğin `headline`'ı.

### title

> The scale's `title`.
Ölçeğin `title`'ı.

### callout

> The scale's `callout`.
Ölçeğin `callout`'u.

### body

> The scale's `body`.
Ölçeğin `body`'si.

### label

> The scale's `label`.
Ölçeğin `label`'ı.

### footnote

> The scale's `footnote`.
Ölçeğin `footnote`'u.

### caption

> The scale's `caption`.
Ölçeğin `caption`'ı.

### code

> The scale's `code`.
Ölçeğin `code`'u.

## EnvironmentValues.pantrixTextStyle

> The style a text is set in where it is given none, for everything inside whatever sets it.
Kendisine stil verilmeyen bir metnin yazıldığı stil; onu verenin içindeki her şey için geçerlidir.

> The theme starts it at its scale's `label`, the base text. A part of a screen that reads in another role sets that one: `.environment(\.pantrixTextStyle, theme.typography.body)`.
Tema onu ölçeğinin `label`'ıyla, temel yazıyla başlatır. Ekranın başka bir rolde okunan bir bölümü o rolü verir: `.environment(\.pantrixTextStyle, theme.typography.body)`.

## View.pantrixTextStyle

> Sets the texts in the view in a style: its font, the height of its lines, the space between its letters, and its colour where it has one. It follows the reader's type size.
Görünümdeki metinleri bir stille yazar: yazı tipi, satırlarının yüksekliği, harflerinin arası ve varsa rengi. Okuyucunun yazı boyutunu izler.

> SwiftUI's own `Text` is set by it too: `Text("Total").pantrixTextStyle(theme.typography.title)`.
SwiftUI'ın kendi `Text`'i de onunla yazılır: `Text("Total").pantrixTextStyle(theme.typography.title)`.

### style

> The style, over the one around it.
Stil; çevresindekinin üstüne gelir.

## PantrixFontFamily

> The family a text is set in.
Bir metnin yazıldığı aile.

### system

> The system's own face, San Francisco.
Sistemin kendi yazı tipi, San Francisco.

### monospaced

> The system's monospaced face: identifiers, values, the lines of a code block.
Sistemin eş aralıklı yazı tipi: kimlikler, değerler, bir kod bloğunun satırları.

### typeface

> A typeface of the library's or of an app's own.
Kütüphanenin ya da bir uygulamanın kendi yazı tipi.

## PantrixTypeface

> A typeface, as the font files it is made of.
Bir yazı tipi, onu oluşturan font dosyalarıyla.

> `PantrixTypography(typeface: brand)` is Pantrix's type scale in it. The files are read where a text is first drawn in one of them, so neither the app's `Info.plist` nor its launch has to name them. A character none of its fonts has is drawn in the system's.
`PantrixTypography(typeface: brand)` Pantrix'in yazı ölçeğini onunla verir. Dosyalar bir metin onlardan biriyle ilk çizildiğinde okunur; bu yüzden onları ne uygulamanın `Info.plist`'inin ne de açılışının anması gerekir. Fontlarının hiçbirinde olmayan bir karakter sistemin fontuyla çizilir.

### fonts

> The fonts, each a file with its weight and its slant.
Fontlar: her biri ağırlığı ve eğikliğiyle bir dosya.

> The fonts, each a file with its weight and its slant. At least one.
Fontlar: her biri ağırlığı ve eğikliğiyle bir dosya. En az bir tane.

### standard

> Pantrix's own typeface, Plus Jakarta Sans, from the library's resources: what a theme draws in when it is given no typography. It is one variable font, whose weights run from extra light to extra bold.
Pantrix'in kendi yazı tipi, Plus Jakarta Sans, kütüphanenin kaynaklarından: tipografi verilmeyen bir temanın çizdiği yazı tipi. Tek bir değişken fonttur; ağırlıkları çok inceden çok kalına uzanır.

## PantrixFont

> One font of a typeface: a file of an app's resources, and the weight and the slant it is drawn for.
Bir yazı tipinin bir fontu: uygulamanın kaynaklarından bir dosya, ve çizildiği ağırlık ile eğiklik.

> A variable font is one file, given once for each weight it is to be drawn in.
Değişken bir font tek dosyadır ve çizileceği her ağırlık için bir kez verilir.

### isItalic

> Whether the file is the slanted one of its weight.
Dosyanın, ağırlığının eğik olanı olup olmadığı.

### resource

> The file's address.
Dosyanın adresi.

### weight

> The weight the file is drawn for.
Dosyanın çizildiği ağırlık.

### resource

> The file's address, such as `Bundle.main.url(forResource: "Brand-Bold", withExtension: "ttf")` gives.
Dosyanın adresi, `Bundle.main.url(forResource: "Brand-Bold", withExtension: "ttf")`'in verdiği gibi.
