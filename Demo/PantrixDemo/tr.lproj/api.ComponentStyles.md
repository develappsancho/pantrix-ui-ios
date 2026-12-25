## PantrixStyles

> Changes to the styles of any number of components.
İstenen sayıda bileşenin stilindeki değişiklikler.

> Given to a theme they hold for the whole app, and by `.pantrixStyles(_:)` for a part of it. A component's style is its preset with the brand's overrides on top, then the theme's, then each enclosing part's from the outside in. A component's own `style` still wins over all of them.
Bir temaya verilince uygulamanın tamamı için, `.pantrixStyles(_:)` ile verilince bir bölümü için geçerlidirler. Bir bileşenin stili hazır ayarıdır; üstüne markanın değişiklikleri, sonra temanınkiler, sonra dıştan içe her bölümünkiler gelir. Bir bileşenin kendi `style`'ı yine hepsinden önce gelir.

### overrides

> The changes, a style for each component. A component given twice gets the later one on top.
Değişiklikler, her bileşen için bir stil. İki kez verilen bir bileşende sonraki üste gelir.

### none

> No changes: every component keeps its preset and its brand's overrides.
Değişiklik yok: her bileşen hazır ayarını ve markasının değişikliklerini korur.

### override

> The changes to one component's style, or nil where these leave it alone.
Tek bir bileşenin stilindeki değişiklikler; bunlar ona dokunmuyorsa nil.

### override key

> The style's type.
Stilin tipi.

### +

> These changes with others on top: where both set a field, the others win.
Bu değişiklikler, üstlerinde başkalarıyla: ikisi de bir alanı veriyorsa ötekiler kazanır.

### +(lhs)

> The changes underneath.
Alttaki değişiklikler.

### +(rhs)

> The changes on top.
Üstteki değişiklikler.

## View.pantrixStyles

> Changes the components' styles in this view alone: denser rows on one settings screen, pill buttons in one dialog.
Bileşenlerin stillerini yalnızca bu görünümde değiştirir: bir ayarlar ekranında daha sık satırlar, bir dialog'da hap biçimli düğmeler.

> The changes add to those already in effect, the theme's and any enclosing view's, and win where both set a field.
Değişiklikler zaten geçerli olanlara, temanınkilere ve dıştaki her görünümünkilere eklenir; ikisi de bir alanı veriyorsa bunlar kazanır.

### styles

> The changes, a style for each component.
Değişiklikler, her bileşen için bir stil.

## PantrixStyle

> A component's geometry and appearance: what a preset decides, and a brand, a theme or a part of a screen can change.
Bir bileşenin geometrisi ve görünüşü: bir hazır ayarın belirlediği; bir markanın, bir temanın ya da ekranın bir bölümünün değiştirebileceği.

> Every field is optional, so one type is both a complete preset and a partial override: `PantrixButtonStyle(shape: .large)` changes the shape and leaves the rest to the style underneath.
Her alan isteğe bağlıdır; böylece tek bir tip hem eksiksiz bir hazır ayar hem kısmi bir değişikliktir: `PantrixButtonStyle(shape: .large)` şekli değiştirir, gerisini alttaki stile bırakır.

### merged

> This style with every field another one sets taken from that one.
Bu stil, bir başkasının verdiği her alan ondan alınmış olarak.

### scaled

> This style with its air multiplied by the interface density, and nothing else.
Bu stil, havası arayüzün yoğunluğuyla çarpılmış olarak; başka hiçbir şeyi değil.

> Heights, paddings, gaps and margins scale; strokes, dividers, elevations, icon sizes and dots do not. A compact screen has less air in it, not thinner hairlines and blurry icons. That cannot be told apart generally, so every style tells it for itself. A scale of 1 gives a style equal to this one.
Yükseklikler, iç boşluklar, aralıklar ve kenar boşlukları ölçeklenir; çizgiler, ayırıcılar, yükseltiler, ikon boyutları ve noktalar ölçeklenmez. Sıkı bir ekranın içinde daha az hava vardır; daha ince çizgiler ve bulanık ikonlar değil. Bu ayrım genel olarak yapılamaz, bu yüzden her stil onu kendisi yapar. 1 ölçeği bununla eşit bir stil verir.

### scaled scale

> The density's scale.
Yoğunluğun ölçeği.

## PantrixStyleKey

> A component's style that a theme can look up and change: it has a name and a preset.
Bir temanın bulup değiştirebileceği bir bileşen stili: bir adı ve bir hazır ayarı vardır.

> The type itself is the key: `theme.style(PantrixButtonStyle.self)` reads it, and `.pantrixStyles(PantrixButtonStyle(shape: .large))` changes it for a part of a screen.
Anahtar tipin kendisidir: `theme.style(PantrixButtonStyle.self)` onu okur, `.pantrixStyles(PantrixButtonStyle(shape: .large))` onu ekranın bir bölümü için değiştirir.

### brandOverride

> The fields a brand's overrides set for this style, or nil where they set none.
Bir markanın değişikliklerinin bu stil için verdiği alanlar; hiç vermiyorlarsa nil.

### brandOverride overrides

> The brand's overrides.
Markanın değişiklikleri.

## PantrixThemeValues.style

> A component's style in effect: its preset, with the brand's, the theme's and the screen's changes on top, at the theme's density.
Bir bileşenin geçerli stili: hazır ayarı, üstünde markanın, temanın ve ekranın değişiklikleriyle, temanın yoğunluğunda.

### override

> What one component changes over all of them, or nil.
Tek bir bileşenin hepsinin üstünde değiştirdiği, ya da nil.

## PantrixComponentTokenOverrides

> A brand's changes to the components' styles, by path: the first part names the style and the rest the field, as in `button.shape` or `icon.size`. A path no style reads changes nothing.
Bir markanın bileşenlerin stillerindeki değişiklikleri, yollarıyla: ilk parça stili, gerisi alanı söyler, `button.shape` ya da `icon.size` gibi. Hiçbir stilin okumadığı bir yol bir şey değiştirmez.

### dimensions

> The sizes the brand sets.
Markanın verdiği ölçüler.

### flags

> What the brand turns on or off.
Markanın açtıkları ya da kapattıkları.

### millis

> The times the brand sets, in milliseconds.
Markanın verdiği süreler, milisaniye olarak.

### shapes

> The shapes the brand sets.
Markanın verdiği şekiller.

> The shapes the brand sets, as steps of its shape scale.
Markanın verdiği şekiller, şekil ölçeğinin adımları olarak.

### dimensions

> The sizes the brand sets: heights, paddings, icon sizes.
Markanın verdiği ölçüler: yükseklikler, iç boşluklar, ikon boyutları.

### flags

> What the brand turns on or off: a bar's hairline (`navigationBar.divider`), a switch's thumb that stays light (`switch.thumbAlwaysLight`).
Markanın açtıkları ya da kapattıkları: bir bar'ın ince çizgisi (`navigationBar.divider`), bir anahtarın hep açık renkli kalan topu (`switch.thumbAlwaysLight`).

### millis

> The times the brand sets, in milliseconds: how long a pointer rests before a tooltip (`tooltip.pointerRestMillis`).
Markanın verdiği süreler, milisaniye olarak: bir imlecin tooltip'ten önce ne kadar beklediği (`tooltip.pointerRestMillis`).

### none

> No overrides: every style keeps its preset.
Değişiklik yok: her stil hazır ayarını korur.

### hasOverrides

> Whether any path belongs to a component.
Bir bileşene ait bir yol olup olmadığı.

### hasOverrides component

> A style's name, such as `button`.
Bir stilin adı, `button` gibi.

### shape

> The shape set at a path, or nil, which leaves the preset's.
Bir yolda verilen şekil; ya da hazır ayarınkini bırakan nil.

### shape path

> The style's name and the field.
Stilin adı ve alan.

### dimension

> The size set at a path, or nil, which leaves the preset's.
Bir yolda verilen ölçü; ya da hazır ayarınkini bırakan nil.

### flag

> What is turned on or off at a path, or nil, which leaves the preset's.
Bir yolda açılan ya da kapatılan; ya da hazır ayarınkini bırakan nil.

### millis

> The time set at a path, in milliseconds, or nil, which leaves the preset's.
Bir yolda verilen süre, milisaniye olarak; ya da hazır ayarınkini bırakan nil.

### iconSize

> The icon size set at a path, a size of its own, or nil, which leaves the preset's.
Bir yolda verilen ikon boyutu, kendi boyutu olarak; ya da hazır ayarınkini bırakan nil.

### iconSize path

> The style's name and the field, as in `button.size.small.iconSize`.
Stilin adı ve alan, `button.size.small.iconSize` gibi.

## PantrixOpacity

> How much of a colour the library's components lay over or under themselves for a state, and on a fill: what a control of an app's own takes to answer a pointer and a press as Pantrix's do.
Kütüphanenin bileşenlerinin bir hâl için ve bir dolgunun üstünde bir rengin ne kadarını üstlerine ya da altlarına serdiği: uygulamanın kendi kontrolünün, imlece ve basışa Pantrix'inkiler gibi yanıt vermek için aldığı.

> Each is a share of the colour's own, from 0 to 1. They are the same in every theme: what a theme changes is the colours they are taken of.
Her biri rengin kendisinin bir payıdır, 0 ile 1 arasında. Her temada aynıdırlar: bir temanın değiştirdiği, payı alınan renklerdir.

### hover

> What is laid over a control while a pointer is over it: its own content colour, in its shape.
İmleç üstündeyken bir kontrolün üstüne serilen: kendi içerik rengi, kendi şeklinde.

### press

> What is laid over a control while it is pressed.
Basılıyken bir kontrolün üstüne serilen.

### switchOff

> The track of a switch that is off, of the colour its edge and its thumb are drawn in.
Kapalı bir anahtarın izi, kenarının ve topunun çizildiği rengin payı olarak.

### lineOnFill

> A line on a fill, of what is written there: a divider in a filled card, a subtle button's edge.
Bir dolgunun üstündeki çizgi, orada yazılanın payı olarak: dolu bir karttaki ayırıcı, subtle bir düğmenin kenarı.

### disabledOnFill

> A control on a fill that cannot be pressed, of what is written there.
Bir dolgunun üstünde basılamayan bir kontrol, orada yazılanın payı olarak.

### quietOnFill

> What stands back on a fill, of what is written there: the tabs that are not selected.
Bir dolgunun üstünde geride duran, orada yazılanın payı olarak: seçili olmayan sekmeler.
