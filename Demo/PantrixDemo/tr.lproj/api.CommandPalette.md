## View.pantrixCommandPalette

> Shows a command palette over the window: every command of the app, found by its name and run from the keyboard, which is what `⌘K` opens.
Pencerenin üstünde bir komut paleti gösterir: uygulamanın her komutu, adıyla bulunur ve klavyeden çalıştırılır; `⌘K`'nın açtığı budur.

> The palette is modal. Its field has the focus as it opens. The arrows move the highlight, the return key runs the highlighted command, and Escape and a press on the scrim close the palette. Closing it before a command does its work is up to `onRun`.
Palet modaldır. Açılınca odak alanındadır. Oklar vurguyu gezdirir, Return tuşu vurgulanan komutu çalıştırır, Escape ve scrim'e basmak paleti kapatır. Komut işini yapmadan önce paleti kapatmak `onRun`'ın işidir.

### colors

> The palette's own colours, in place of the theme's.
Paletin kendi renkleri, temanınkilerin yerine.

### commands

> Every command, in the order they are listed under their groups. No two have one key.
Her komut, gruplarının altında listelendikleri sırayla. İki komut aynı anahtarı taşımaz.

### empty

> What stands in the list's place while nothing matches and the app is not searching, given what is typed, in place of `emptyText`.
Hiçbir şey eşleşmezken ve uygulama aramıyorken, `emptyText` yerine listenin yerinde duran; ona yazılan verilir.

### emptyText

> What stands in the list's place while nothing matches: the theme's words for it unless given.
Hiçbir şey eşleşmezken listenin yerinde duran: verilmezse temanın bunun için sözleri.

### footer

> What stands under the list, past a line: the keys that move and run.
Listenin altında, bir çizginin ardında duran: gezdiren ve çalıştıran tuşlar.

### groups

> What the palette says of its groups besides their commands.
Paletin, gruplarının komutları dışında söyledikleri.

### onRun

> Runs a command. Close the palette here.
Bir komutu çalıştırır. Paleti burada kapat.

### placeholder

> What the empty field shows: the theme's words for searching commands unless given.
Boş alanın gösterdiği: verilmezse temanın komut aramak için sözleri.

### presentation

> How the palette is shown: a panel near the top of the window, over the whole window, or the one in a wide window and the other in a narrow one.
Paletin nasıl gösterildiği: pencerenin üstüne yakın bir panel, bütün pencerenin üstünde ya da geniş bir pencerede biri, dar bir pencerede öteki.

### query

> What is typed in the field, for an app that searches for commands of its own as it changes. The palette empties it as it closes.
Alana yazılan; o değiştikçe kendi komutlarını arayan bir uygulama için. Palet kapanırken onu boşaltır.

### searching

> Whether the app is searching for commands for what is typed: a spinner turns at the field's end.
Uygulamanın yazılan için komut arayıp aramadığı: alanın sonunda bir spinner döner.

### style

> This palette's own changes to the theme's `PantrixCommandPaletteStyle`.
Bu paletin, temanın `PantrixCommandPaletteStyle`'ında yaptığı değişiklikler.

### tagKey

> The palette's automation key: it is `CommandPalette_<tagKey>`, its field `CommandPalette_<tagKey>.TextField_query` and a command's row `CommandPalette_<tagKey>.Command_<key>`.
Paletin otomasyon anahtarı: palet `CommandPalette_<tagKey>`, alanı `CommandPalette_<tagKey>.TextField_query`, bir komutun satırı `CommandPalette_<tagKey>.Command_<key>` olur.

### visible

> Whether the palette is shown. It is set to false as the person closes it.
Paletin gösterilip gösterilmediği. Kullanıcı kapatınca false yapılır.

## PantrixCommand

> One command of a command palette: what a person reads, where it is listed, and what else finds it.
Bir komut paletinin tek bir komutu: kullanıcının okuduğu, altında listelendiği yer ve onu başka neyin bulduğu.

### alwaysListed

> Whether the command is listed whatever is typed.
Komutun, ne yazılırsa yazılsın listelenip listelenmediği.

### enabled

> Whether the command can be run now.
Komutun şimdi çalıştırılıp çalıştırılamadığı.

### group

> The heading the command is listed under, or nil.
Komutun altında listelendiği başlık ya da nil.

### key

> The command's own key, the same in every language.
Komutun kendi anahtarı, her dilde aynı.

### keywords

> Other words that find the command.
Komutu bulduran başka sözler.

### label

> What the command does, as a person reads it.
Komutun ne yaptığı, kullanıcının okuduğu gibi.

### leading

> What stands before the label in place of an icon: a request's method on a tag.
Etiketin önünde, ikonun yerine duran: bir etiketin üstünde bir isteğin yöntemi.

### monospace

> Whether the label is set in the code's type.
Etiketin kodun yazısıyla yazılıp yazılmadığı.

### shortcut

> The keys that run the same thing.
Aynı şeyi çalıştıran tuşlar.

### supportingText

> A second line under the label.
Etiketin altında ikinci bir satır.

### trailing

> What stands after the label and before the shortcut: a short value.
Etiketten sonra, kısayoldan önce duran: kısa bir değer.

### key

> The command's own key, the same in every language: what the palette's `run` event is given, and its row's automation key unless `tagKey` is given. No two commands of a palette have one key.
Komutun kendi anahtarı, her dilde aynı: paletin `run` olayına verilen ve `tagKey` verilmedikçe satırının otomasyon anahtarı. Bir paletin iki komutu aynı anahtarı taşımaz.

### group

> The heading the command is listed under, or nil for one listed under none.
Komutun altında listelendiği başlık; hiçbir başlığın altında listelenmeyen için nil.

### shortcut

> The keys that run the same thing, written at the row's end as the system writes them. Binding them is `commandShortcuts`'s.
Aynı şeyi çalıştıran tuşlar, satırın sonunda sistemin yazdığı gibi yazılır. Onları bağlamak `commandShortcuts`'ın işidir.

### keywords

> Other words that find the command: what another app calls it.
Komutu bulduran başka sözler: başka bir uygulamanın ona ne dediği.

### enabled

> Whether the command can be run now. One that cannot is listed, faint, and the arrows pass it by.
Komutun şimdi çalıştırılıp çalıştırılamadığı. Çalıştırılamayan listede soluk durur ve oklar onu atlar.

### supportingText

> A second line under the label, smaller and quieter: what the command opens. A search finds the command by it.
Etiketin altında, daha küçük ve daha sessiz ikinci bir satır: komutun neyi açtığı. Arama komutu onunla da bulur.

### alwaysListed

> Whether the command is listed whatever is typed: one the app found itself for it. It comes first in its group.
Komutun, ne yazılırsa yazılsın listelenip listelenmediği: uygulamanın yazılan için kendisinin bulduğu bir komut. Grubunun başında gelir.

### monospace

> Whether the label is set in the code's type, as an id or a path is.
Etiketin, bir kimlik ya da bir yol gibi, kodun yazısıyla yazılıp yazılmadığı.

## PantrixCommandGroup

> What a command palette says of one of its groups besides its commands.
Bir komut paletinin, gruplarından birinin komutları dışında söyledikleri.

> A group that no listed command names is listed too while it is `loading` or has a `note`.
Listelenen hiçbir komutun adlandırmadığı bir grup da `loading` iken ya da bir `note`'u varken listelenir.

### count

> What the heading writes at its end.
Başlığın sonuna yazdığı.

### loading

> Whether the group's commands are still being searched.
Grubun komutlarının hâlâ aranıp aranmadığı.

### name

> The group, as its commands name it.
Grup, komutlarının onu adlandırdığı gibi.

### note

> A line under the group's commands.
Grubun komutlarının altında bir satır.

### noteLeading

> What stands before the note: a lock.
Notun önünde duran: bir kilit.

### note

> A line under the group's commands: why something is not there.
Grubun komutlarının altında bir satır: bir şeyin neden orada olmadığı.

### loading

> Whether the group's commands are still being searched: rows of placeholders stand under its heading.
Grubun komutlarının hâlâ aranıp aranmadığı: başlığının altında yer tutucu satırlar durur.

### count

> What the heading writes at its end, as the app words it: `3 matches`.
Başlığın sonuna yazdığı, uygulamanın sözleriyle: `3 matches`.

## PantrixCommandPalettePresentation

> How a command palette is shown.
Bir komut paletinin nasıl gösterildiği.

### panel

> A panel near the top of the window, over a scrim.
Pencerenin üstüne yakın, bir scrim'in üstünde bir panel.

### fullScreen

> Over the whole window, the field at its top with a button beside it that closes the palette.
Bütün pencerenin üstünde, alanı en üstte ve yanında paleti kapatan bir düğmeyle.

### adaptive

> Over the whole window where that is as narrow as a phone, and a panel in every wider one. The window is asked as the palette opens.
Pencere telefon kadar darsa bütün pencerenin üstünde, daha geniş her pencerede bir panel. Pencereye palet açılırken bakılır.

## PantrixCommandPaletteStyle

> The geometry of a command palette: the panel, where it stands, and the rows of its list.
Bir komut paletinin geometrisi: panel, durduğu yer ve listesinin satırları.

> A style that sets what it is given of `shape`, `maxWidth`, `maxHeight`, `elevation`, `margin`, `topSpace`, `itemHeight`, `itemHorizontalPadding`, `iconSize` and `iconGap`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `maxWidth`, `maxHeight`, `elevation`, `margin`, `topSpace`, `itemHeight`, `itemHorizontalPadding`, `iconSize` ve `iconGap`.

### maxWidth

> The widest the panel grows in a wide window.
Panelin geniş bir pencerede en çok ne kadar genişlediği.

### maxHeight

> The tallest the panel grows in a tall window. A lower window, and the keyboard, make it less.
Panelin yüksek bir pencerede en çok ne kadar yükseldiği. Daha alçak bir pencere ve klavye onu kısaltır.

### elevation

> The panel's shadow.
Panelin gölgesi.

### margin

> The least room between the panel and the window's safe area.
Panelle pencerenin güvenli alanı arasındaki en az boşluk.

### topSpace

> The room above the panel, past `margin`.
Panelin üstünde, `margin`'in ötesindeki boşluk.

### itemHeight

> The least height of a command's row, where a finger does not need more.
Bir komutun satırının en az yüksekliği, bir parmağın daha çoğunu istemediği yerde.

### itemHorizontalPadding

> The room between a row's sides and what it holds, and a heading's.
Bir satırın yanlarıyla içindekiler arasındaki boşluk, bir başlığınki de.

### iconSize

> The size of a command's icon.
Bir komutun ikonunun boyutu.

### iconGap

> The room between a command's icon, its label and its shortcut.
Bir komutun ikonu, etiketi ve kısayolu arasındaki boşluk.

## PantrixCommandPaletteColors

> What a command palette is painted with, in place of the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Bir komut paletinin, temanın renkleri yerine boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for what is written on the panel, unless `content` is given too, and a `highlightedContainer` brings its pair for the highlighted row.
Temanın rol renklerinden biri olan bir `container`, `content` ayrıca verilmedikçe panelde yazılan için temanın onunla eşlediği rengi getirir; bir `highlightedContainer` de vurgulanan satır için kendi eşini getirir.

> Colours that set what they are given of `container`, `content`, `highlightedContainer`, `highlightedContent`, `heading` and `scrim`.
Şunlardan verilenleri belirleyen renkler: `container`, `content`, `highlightedContainer`, `highlightedContent`, `heading` ve `scrim`.

### content

> A command's label and its icon: the theme's `textPrimary`.
Bir komutun etiketi ve ikonu: temanın `textPrimary`'si.

### highlightedContainer

> The fill behind the command the return key runs: the primary role's `container`.
Return tuşunun çalıştırdığı komutun arkasındaki dolgu: birincil rolün `container`'ı.

### highlightedContent

> That command's label, icon and shortcut: the primary role's `onContainer`.
O komutun etiketi, ikonu ve kısayolu: birincil rolün `onContainer`'ı.

### heading

> A group's heading, a shortcut, and what stands in the list's place where nothing matches: the theme's `textSecondary` on the theme's own grounds, and `content` on another fill.
Bir grubun başlığı, bir kısayol ve hiçbir şey eşleşmezken listenin yerinde duran: temanın kendi zeminlerinde temanın `textSecondary`'si, başka bir dolguda `content`.

### scrim

> The dimming laid over the app behind the palette, with its own opacity: the theme's `scrim`.
Paletin arkasında uygulamanın üstüne serilen karartma, kendi saydamlığıyla: temanın `scrim`'i.

## View.commandShortcuts

> Runs the commands that have a shortcut as it is pressed, wherever the focus is.
Kısayolu olan komutları, odak nerede olursa olsun, kısayollarına basılınca çalıştırır.

### commands

> The commands. One that has no shortcut, or cannot be run now, is not heard.
Komutlar. Kısayolu olmayan ya da şimdi çalıştırılamayan duyulmaz.

### onRun

> Runs a command.
Bir komutu çalıştırır.

## PantrixShortcut

> A key, and the ones held with it: `PantrixShortcut("k", command: true)` is `⌘K`.
Bir tuş ve onunla birlikte basılı tutulanlar: `PantrixShortcut("k", command: true)`, `⌘K`'dır.

> A mark that stands on another key of each keyboard is a shortcut by the character that is typed, whichever key and modifiers type it: `PantrixShortcut(character: "?")` is Shift and `/` on an English keyboard, and Shift and `*` on a Turkish one.
Her klavyede başka bir tuşun üstünde duran bir işaret, hangi tuş ve yanındakiler yazarsa yazsın, yazılan karaktere göre bir kısayoldur: `PantrixShortcut(character: "?")` İngilizce bir klavyede Shift ile `/`, Türkçe bir klavyede Shift ile `*` olur.

### alt

> Whether Option is held.
Option'ın basılı tutulup tutulmadığı.

### command

> Whether Command is held.
Command'ın basılı tutulup tutulmadığı.

### key

> The key: `"k"`, `.return`, `.upArrow`.
Tuş: `"k"`, `.return`, `.upArrow`.

> The key. For a shortcut that is a `character` it is the one that has that character by itself.
Tuş. Bir `character` olan bir kısayolda, o karakteri kendi başına taşıyan tuştur.

### shift

> Whether Shift is held.
Shift'in basılı tutulup tutulmadığı.

### isPressed

> Whether a press of a key is this shortcut, and no other key is held with it: or types its character, with neither Command nor Control held.
Bir tuşa basışın, onunla birlikte başka bir tuş basılı tutulmadan, bu kısayol olup olmadığı: ya da Command ve Control basılı değilken onun karakterini yazıp yazmadığı.

### isPressed press

> The press.
Basış.

### keys

> The marks the shortcut is written in, a key each and in Apple's order: `["⌥", "⇧", "⌘", "K"]`.
Kısayolun yazıldığı işaretler, tuş başına bir tane ve Apple'ın sırasıyla: `["⌥", "⇧", "⌘", "K"]`.

### written

> The shortcut as the system writes it: `⇧⌘K`.
Kısayol, sistemin yazdığı gibi: `⇧⌘K`.

### character

> The character that is typed, or nil for a shortcut that is a key.
Yazılan karakter, ya da bir tuş olan bir kısayolda nil.

> A shortcut by the character that is typed, by whichever key of the keyboard has it.
Klavyenin hangi tuşunda olursa olsun, yazılan karaktere göre bir kısayol.

> It takes no modifiers: those the keyboard types it with are the keyboard's own. A letter is told from its capital.
Yanında basılı tutulan tuş almaz: karakteri yazdıran tuşlar klavyenin kendi işidir. Bir harf büyüğünden ayrı tutulur.

> The character: one that is written, and no space or line's end. Those are keys, as `.space`.
Karakter: yazılan bir şey; boşluk ya da satır sonu değil. Onlar `.space` gibi tuşlardır.

### keys strings

> The words of the reader's language, `theme.strings`, for the one key a keyboard writes no name on: the space bar.
Okuyanın dilindeki sözler, `theme.strings`; bir klavyenin üstüne ad yazmadığı tek tuş, boşluk çubuğu için.

### written strings

> The words of the reader's language, for the space bar.
Boşluk çubuğu için, okuyanın dilindeki sözler.

## View.onShortcut

> Runs something when a shortcut is pressed while the view is on the screen, wherever the focus is.
Görünüm ekrandayken, odak nerede olursa olsun, bir kısayola basılınca bir şey çalıştırır.

> iOS lists it to somebody who holds Command down on a keyboard. Of two views on a screen with the same shortcut the outer one runs, and the theme's diagnostics report the other.
iOS onu, klavyede Command'ı basılı tutan birine listeler. Bir ekranda aynı kısayolu olan iki görünümden dıştaki çalışır, temanın tanılaması ötekini bildirir.

> A shortcut that is a character, `PantrixShortcut(character: "?")`, runs where nothing takes the key: a field that has the focus writes it, a list that is walked by what is typed walks, and a view's own `onKeyPress` that handles it has it alone. Of two with one character the inner one runs, and the system lists neither.
Bir karakter olan bir kısayol, `PantrixShortcut(character: "?")`, tuşu hiçbir şeyin almadığı yerde çalışır: odağı olan bir alan onu yazar, yazılanla gezilen bir liste gezinir, onu karşılayan bir görünümün kendi `onKeyPress`'i de tek başına alır. Aynı karakterli iki kısayoldan içteki çalışır; sistem ikisini de listelemez.

### enabled

> Whether it runs.
Çalışıp çalışmadığı.

### onTrigger

> What is run.
Çalıştırılan.

### shortcut

> The key, and the ones held with it.
Tuş ve onunla birlikte basılı tutulanlar.

### title

> What the shortcut does, as the system lists it, in the app's language.
Kısayolun ne yaptığı, sistemin listelediği gibi, uygulamanın dilinde.
