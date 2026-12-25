## PantrixText

> Text in one of the theme's type roles, which a screen reader hears as prose, a heading, a label or not at all.
Temanın yazı rollerinden birinde bir metin; ekran okuyucu onu düz yazı, başlık ya da etiket olarak duyar, ya da hiç duymaz.

> Its colour is the one it is given, or else its style's, or else the theme's `textPrimary` on the theme's own grounds, the page, a surface and a card. On a fill it is the colour that is written there.
Rengi kendisine verilendir; verilmezse stilinin rengi, o da yoksa temanın kendi zeminlerinde, yani sayfada, bir yüzeyde ve bir kartta, temanın `textPrimary`'si. Bir dolgunun üstünde orada yazılan renktir.

### color

> The text's colour: the style's, the content colour of where it stands, or `textPrimary` unless given.
Metnin rengi: verilmezse stilin rengi, durduğu yerin içerik rengi ya da `textPrimary`.

### maxLines

> The most lines the text takes, or nil for as many as it needs.
Metnin en çok kaç satır tuttuğu; gerektiği kadarı için nil.

### minLines

> The least lines the text is tall.
Metnin en az kaç satır yüksekliğinde olduğu.

### overflow

> Where a text that is longer than its lines is cut.
Satırlarından uzun bir metnin nereden kesildiği.

### role

> What the text is, for a screen reader.
Metnin ekran okuyucu için ne olduğu.

### selectable

> Whether a person can select the text and copy it.
Bir kişinin metni seçip kopyalayıp kopyalayamayacağı.

### softWrap

> Whether the text wraps where its width ends.
Metnin, genişliğinin bittiği yerde alt satıra geçip geçmediği.

### style

> The text's style: the base text unless given, which is the theme's `label` or what a part of the screen around sets.
Metnin stili: verilmezse temel yazı; o da temanın `label`'ı ya da ekranın çevredeki bölümünün verdiğidir.

### tagKey

> The text's automation key: the text is `Text_<tagKey>`. Without one it has no tag.
Metnin otomasyon anahtarı: metin `Text_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### text

> The text.
Metin.

### textAlign

> How the lines are aligned in the text's width, or nil to leave it to the view around.
Satırların metnin genişliği içinde nasıl hizalandığı; bunu çevredeki görünüme bırakmak için nil.

> Makes a text whose parts have a look of their own, and links that open.
Parçalarının kendi görünüşü olan ve bağlantıları açılan bir metin kurar.

> A link is in the theme's colour for one and underlined, unless its own attributes say otherwise: told apart by its colour alone, it would be lost on whoever cannot tell the two colours apart.
Kendi öznitelikleri başka bir şey söylemedikçe bir bağlantı temanın bağlantı rengindedir ve altı çizilidir: yalnızca rengiyle ayrılsaydı, iki rengi ayırt edemeyen onu göremezdi.

### color

> The colour of what has none of its own.
Kendi rengi olmayanın rengi.

### style

> The style of what has none of its own: the base text unless given.
Kendi stili olmayanın stili: verilmezse temel yazı.

### text

> The text, with its attributes and links.
Metin, öznitelikleri ve bağlantılarıyla.

## PantrixTextRole

> What a piece of text is, which decides how a screen reader treats it.
Bir metnin ne olduğu; ekran okuyucunun ona nasıl davranacağını bu belirler.

> A visual style is not a substitute: a text styled like a heading but not marked as one is invisible to the way every screen reader user skims a page, from heading to heading.
Görsel bir stil bunun yerini tutmaz: başlık gibi yazılmış ama başlık olarak işaretlenmemiş bir metin, ekran okuyucu kullanan herkesin bir sayfaya göz gezdirme yolunda, başlıktan başlığa gezinirken görünmez.

### paragraph

> Ordinary prose.
Düz yazı.

### heading

> A heading of a level: 1 for the page's title, 2 for its sections, and so on down.
Bir düzeyde başlık: sayfanın başlığı için 1, bölümleri için 2, ve böyle aşağı doğru.

### label

> A name of a control or a value.
Bir kontrolün ya da bir değerin adı.

### decorative

> A text already announced by something else, such as the letters in an avatar whose name a screen reader says. It is not read.
Başka bir şeyin zaten duyurduğu bir metin; adını ekran okuyucunun söylediği bir avatarın içindeki harfler gibi. Okunmaz.
