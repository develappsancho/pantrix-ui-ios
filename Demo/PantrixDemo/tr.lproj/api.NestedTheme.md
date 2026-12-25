## PantrixTheme

> Everything inside it is drawn in a theme: put it round an app's content, once.
İçindeki her şey bir temayla çizilir: bir uygulamanın içeriğinin çevresine bir kez konur.

> What it is not given is Pantrix's own, light or dark as the system is, in the app's language where Pantrix has its words and in English elsewhere. A theme inside another takes from that one whatever it is not given: `PantrixTheme(density: .compact)` round one part of a screen makes that part denser and changes nothing else.
Verilmeyen her şey Pantrix'in kendisininkidir: sistem nasılsa öyle açık ya da koyu; Pantrix'in sözleri uygulamanın dilinde varsa o dilde, yoksa İngilizce. Başka bir temanın içindeki tema, kendisine verilmeyen her şeyi o temadan alır: ekranın bir bölümünün çevresindeki `PantrixTheme(density: .compact)` o bölümü sıkılaştırır ve başka hiçbir şeyi değiştirmez.

> A view reads it with `@Environment(\.pantrixTheme)`.
Bir görünüm onu `@Environment(\.pantrixTheme)` ile okur.

> Each part that is not given is the enclosing theme's, and outside one the preset's or Pantrix's own.
Verilmeyen her parça dıştaki temanınkidir; dışında bir tema yoksa preset'inki ya da Pantrix'in kendisininki.

### analytics

> Where the components tell what a person did with them: nowhere unless given.
Bileşenlerin, bir kişinin onlarla ne yaptığını bildirdiği yer: verilmezse hiçbir yer.

### colors

> The colour roles, whatever the theme's tone.
Renk rolleri, temanın tonu ne olursa olsun.

### componentOverrides

> The brand's changes to the components' styles, by path.
Markanın bileşenlerin stillerindeki değişiklikleri, yollarıyla.

### content

> What is drawn in the theme.
Temayla çizilen.

### darkTheme

> Whether the theme is dark: as the theme around, or as the system, unless given. An app that lets its reader choose gives it, and what the system draws in the window follows.
Temanın koyu olup olmadığı: verilmezse çevresindeki tema ya da sistem nasılsa öyle. Okuruna seçtiren bir uygulama onu verir; sistemin pencerede çizdikleri de ona uyar.

### density

> How much air the interface has.
Arayüzün ne kadar havası olduğu.

### diagnostics

> What takes the findings of the checks of the running screen: nothing is looked for unless given.
Çalışan ekranın denetimlerinin bulgularını alan: verilmezse hiçbir şey aranmaz.

### elevation

> The elevation scale.
Yükselti ölçeği.

### followSystemBars

> Whether the status bar, the keyboard and the system's own sheets are as dark as the outermost theme, where that is given `darkTheme` or `colors`. It asks SwiftUI for it with `preferredColorScheme`, whose outermost call is the one that counts: a screen's own is not heard under the theme.
En dıştaki temaya `darkTheme` ya da `colors` verildiğinde durum çubuğunun, klavyenin ve sistemin kendi sheet'lerinin o tema kadar koyu olup olmadığı. Bunu SwiftUI'dan `preferredColorScheme` ile ister; onun da en dıştaki çağrısı geçerlidir: temanın altındaki bir ekranın kendi çağrısı duyulmaz.

### haptics

> What plays the components' haptics: the device's own unless given.
Bileşenlerin dokunsal geri bildirimini çalan: verilmezse cihazın kendisi.

### iconSizes

> The icon size scale.
İkon boyutu ölçeği.

### breakpoints

> The widths and the heights the window's classes start at, for the content and for what opens over it: those of the window around, or `standard` ones, unless given.
İçerik için ve onun üstünde açılanlar için pencerenin sınıflarının başladığı genişlikler ve yükseklikler: verilmezse çevredeki pencereninkiler, o da yoksa `standard` olanlar.

### layouts

> The page's grid at each width of the window.
Pencerenin her genişliğinde sayfanın ızgarası.

### locale

> The language the components speak and lay out in: the app's unless given.
Bileşenlerin konuştuğu ve yerleştiği dil: verilmezse uygulamanınki.

### motion

> The durations and the curves. Unless given, nothing moves while the system asks for less motion.
Süreler ve eğriler. Verilmezse, sistem daha az hareket isterken hiçbir şey hareket etmez.

### platform

> iOS's conventions the components follow: the touch target and the focus ring.
Bileşenlerin uyduğu iOS gelenekleri: dokunma hedefi ve odak halkası.

### preset

> The brand's look: its colours, type, corners and changes to the components.
Markanın görünüşü: renkleri, yazısı, köşeleri ve bileşenlerdeki değişiklikleri.

### shadows

> The shadow scale.
Gölge ölçeği.

### shapes

> The brand's corners.
Markanın köşeleri.

### spacing

> The spacing scale, before the density scales it.
Boşluk ölçeği, yoğunluk onu ölçeklemeden önceki hâliyle.

### strings

> The components' own words: Pantrix's pack for the language unless given.
Bileşenlerin kendi sözleri: verilmezse Pantrix'in o dil için paketi.

### styles

> Changes to the components' styles.
Bileşenlerin stillerindeki değişiklikler.

### testTagPolicy

> Whether the components carry their automation tags.
Bileşenlerin otomasyon etiketlerini taşıyıp taşımadığı.

### typography

> The type scale.
Yazı ölçeği.

### window

> The window the content is told it is in: the one it is drawn in unless given.
İçeriğe içinde olduğu söylenen pencere: verilmezse çizildiği pencere.

## PantrixThemeValues

> The theme in effect: the colours, the type, the sizes and the words a view draws itself with.
Geçerli tema: bir görünümün kendini çizdiği renkler, yazı, boyutlar ve sözler.

> Outside a `PantrixTheme` it is Pantrix's own light one, in English.
Bir `PantrixTheme`'in dışında Pantrix'in kendi açık temasıdır, İngilizce.

### colors

> The colour roles.
Renk rolleri.

### density

> The interface density.
Arayüzün yoğunluğu.

### motion

> The durations and the curves things move with.
Hareket edenlerin izlediği süreler ve eğriler.

### locale

> The language the components speak.
Bileşenlerin konuştuğu dil.

### strings

> The components' own words.
Bileşenlerin kendi sözleri.

### componentOverrides

> The brand's changes to the components' styles.
Markanın bileşenlerin stillerindeki değişiklikleri.

### styles

> The theme's and the enclosing views' changes to the components' styles.
Temanın ve dıştaki görünümlerin bileşenlerin stillerindeki değişiklikleri.

### analytics

> Where the components tell what a person did with them.
Bileşenlerin, bir kişinin onlarla ne yaptığını bildirdiği yer.

### haptics

> What plays the components' haptics.
Bileşenlerin dokunsal geri bildirimini çalan.

### diagnostics

> What takes the findings of the checks of the running screen.
Çalışan ekranın denetimlerinin bulgularını alan.

### spacing

> The spacing scale, at the theme's density.
Boşluk ölçeği, temanın yoğunluğunda.

### platform

> iOS's conventions the components follow, at the theme's density.
Bileşenlerin uyduğu iOS gelenekleri, temanın yoğunluğunda.

### isDark

> Whether the theme is a dark one.
Temanın koyu bir tema olup olmadığı.

### layout

> The page's grid in a window, at the theme's density.
Bir pencerede sayfanın ızgarası, temanın yoğunluğunda.

### layout window

> The window, `@Environment(\.pantrixWindow)`.
Pencere, `@Environment(\.pantrixWindow)`.

### shadow

> The shadow a style asks for, on the theme's scale.
Bir stilin istediği gölge, temanın ölçeğinde.

## PantrixLocale

> The language the components speak and lay out in.
Bileşenlerin konuştuğu ve yerleştiği dil.

### firstDayOfWeek

> The day a week starts on, 1 for Monday to 7 for Sunday: the language's own unless given.
Bir haftanın başladığı gün, Pazartesi için 1'den Pazar için 7'ye: verilmezse dilin kendisininki.

### languageTag

> The language, `tr` or `en-GB`.
Dil, `tr` ya da `en-GB`.

### layoutDirection

> The side a line starts at: the language's own unless given. A layout from the right is tried with `PantrixLocale("en", layoutDirection: .rightToLeft)`.
Bir satırın başladığı yan: verilmezse dilin kendisininki. Sağdan başlayan bir düzen `PantrixLocale("en", layoutDirection: .rightToLeft)` ile denenir.

> The language of one of the system's locales: what a theme speaks unless it is given another.
Sistemin yerel ayarlarından birinin dili: başka bir dil verilmeyen bir temanın konuştuğu.

### locale

> The locale, such as the one of SwiftUI's environment.
Yerel ayar, SwiftUI'ın ortamındaki gibi.

### languageTag

> The language as BCP 47 writes it: `tr`, `en-GB`.
Dil, BCP 47'nin yazdığı gibi: `tr`, `en-GB`.

### layoutDirection

> The side a line of the language starts at.
Dilin bir satırının başladığı yan.

### firstDayOfWeek

> The day a week starts on, 1 for Monday to 7 for Sunday.
Bir haftanın başladığı gün, Pazartesi için 1'den Pazar için 7'ye.

### english

> English, left to right.
İngilizce, soldan sağa.

### turkish

> Turkish, left to right.
Türkçe, soldan sağa.

### arabic

> Arabic, right to left.
Arapça, sağdan sola.

### language

> The language alone, without its script and its region: `en` of `en-GB`.
Yalnızca dil, yazısı ve bölgesi olmadan: `en-GB`'nin `en`'i.

### fold

> A text without the difference between its capitals and its small letters, as this language pairs them: `I` is `ı` in Turkish and in Azerbaijani, and `i` everywhere else.
Bir metin, büyük ve küçük harflerinin arasındaki fark olmadan, bu dilin onları eşlediği gibi: `I` Türkçede ve Azericede `ı`, başka her yerde `i` olur.

### fold text

> The text to fold.
Farkı kaldırılacak metin.

### contains

> Whether a text has another in it, whatever the capitals of either.
Harfleri büyük de olsa küçük de olsa, bir metnin içinde bir başkasının bulunup bulunmadığı.

### contains part

> What is looked for.
Aranan.

### contains text

> The text that is searched.
İçinde aranan metin.

### areInOrder

> Whether one text comes before another in this language's alphabet, whatever their capitals: `ç` after `c` and before `d` in Turkish. `names.sorted { locale.areInOrder($0, $1) }`.
Harfleri büyük de olsa küçük de olsa, bu dilin alfabesinde bir metnin ötekinden önce gelip gelmediği: Türkçede `ç`, `c`'den sonra ve `d`'den önce gelir. `names.sorted { locale.areInOrder($0, $1) }`.

### areInOrder first

> The text that is to come first.
Önce gelmesi beklenen metin.

### areInOrder second

> The text that is to come after it.
Ondan sonra gelmesi beklenen metin.

### textOrder

> How two texts stand to each other in this language's alphabet, whatever their capitals.
Harfleri büyük de olsa küçük de olsa, iki metnin bu dilin alfabesinde birbirine göre sırası.

### textOrder first

> The one text.
Metinlerin biri.

### textOrder second

> The other text.
Öteki metin.

## PantrixAnalytics

> Where the components tell what a person did with them: the one place an app connects its analytics product at.
Bileşenlerin, bir kişinin onlarla ne yaptığını bildirdiği yer: bir uygulamanın analitik ürününü bağladığı tek yer.

> Make it a class, or a structure without closures: a theme that is given another one each time it is drawn draws everything inside it again.
Bir sınıf ya da closure'ı olmayan bir yapı olmalıdır: her çizilişinde başka bir tane verilen bir tema, içindeki her şeyi yeniden çizer.

### track

> Takes an event.
Bir olayı alır.

### track event

> What was done.
Yapılan iş.

## PantrixUIEvent

> Something a person did with a component, as it is told to an analytics product.
Bir kişinin bir bileşenle yaptığı bir şey, bir analitik ürününe bildirildiği hâliyle.

> It says which component and what was done, and never what was typed or read: a text of the screen does not go into an event.
Hangi bileşen olduğunu ve ne yapıldığını söyler, yazılanı ya da okunanı hiçbir zaman: ekrandaki bir metin olaya girmez.

### action

> What was done with it.
Onunla yapılan.

### component

> The component, by its name.
Bileşen, adıyla.

### props

> What more there is to say.
Söylenecek başka ne varsa.

### screen

> The screen or the section it stands in.
İçinde durduğu ekran ya da bölüm.

### testTag

> The component's automation tag.
Bileşenin otomasyon etiketi.

### component

> The component, by its name: `Button`.
Bileşen, adıyla: `Button`.

### action

> What was done with it: `click`.
Onunla yapılan: `click`.

### testTag

> The component's automation tag, which tells one button from another in every language.
Bileşenin otomasyon etiketi; bir düğmeyi ötekinden her dilde ayırır.

### screen

> The screen or the section it stands in, as `PantrixTestScope` names it.
İçinde durduğu ekran ya da bölüm, `PantrixTestScope`'un adlandırdığı gibi.

### props

> What more there is to say, such as the key of the option that was chosen.
Söylenecek başka ne varsa, seçilen seçeneğin anahtarı gibi.

## PantrixDesignPreset

> A brand's look in one place: its colours, its type, its corners and its changes to the components.
Bir markanın görünüşü tek yerde: renkleri, yazısı, köşeleri ve bileşenlerdeki değişiklikleri.

### colors

> The brand's colours.
Markanın renkleri.

### colors dark

> Whether the dark set is asked for.
Koyu setin istenip istenmediği.

### typography

> The brand's type scale.
Markanın yazı ölçeği.

### name

> The brand's name.
Markanın adı.

## PantrixPreviewTheme

> Pantrix's theme as a preview shows a screen: in the dark or the light, in the window and at the moment the preview chooses.
Bir önizlemenin bir ekranı gösterdiği Pantrix teması: önizlemenin seçtiği gibi koyu ya da açık, seçtiği pencerede ve seçtiği anda.

> The app's own theme goes inside it, and keeps what this one sets unless it sets it itself. Nothing moves, so that nothing is drawn halfway.
Uygulamanın kendi teması onun içine konur ve kendisi vermedikçe bunun verdiğini korur. Hiçbir şey hareket etmez; böylece hiçbir şey yarı yolda çizilmez.

### clock

> The time the screen reads, or nil for the device's.
Ekranın okuduğu zaman; cihazınki için nil.

### content

> The screen, in the app's own theme.
Ekran, uygulamanın kendi temasıyla.

### dark

> Whether the screen is in the dark theme.
Ekranın koyu temada olup olmadığı.

### window

> The window the screen is told it is in, its size and its folds, or nil for the preview's own.
Ekrana içinde olduğu söylenen pencere, boyutu ve kat yerleriyle; önizlemenin kendisininki için nil.
