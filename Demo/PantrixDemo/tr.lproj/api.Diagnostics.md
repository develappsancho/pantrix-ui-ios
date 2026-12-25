## PantrixDiagnostics

> Takes what the checks of the running screen find: colours that do not read, touch targets too small, tags carried twice.
Çalışan ekranın denetimlerinin bulduğunu alır: okunmayan renkler, çok küçük dokunma hedefleri, iki kez taşınan etiketler.

> Give a theme one in a debug build: `PantrixTheme(diagnostics: .log) { … }`. Nothing is looked for while a theme has none.
Bir hata ayıklama derlemesinde temaya bir tane ver: `PantrixTheme(diagnostics: .log) { … }`. Temada hiçbiri yokken hiçbir şey aranmaz.

### report

> Takes a finding. The same thing is told once for as long as it lasts.
Bir bulguyu alır. Aynı şey, sürdüğü sürece bir kez söylenir.

### report finding

> What was found.
Bulunan.

## PantrixFindings

> Keeps what the diagnostics find, for a list on the screen or for a test: what a diagnostics inspector shows.
Tanılamanın bulduklarını, ekrandaki bir liste ya da bir test için saklar: bir tanılama inspector'ının gösterdiği.

### next

> Takes each finding too, such as the log.
Her bulguyu ayrıca alan, örneğin günlük.

### all

> The findings, each once, in the order they came.
Bulgular, her biri bir kez, geldikleri sırayla.

### report

> Keeps a `finding`, once.
Bir `finding`'i bir kez saklar.

### clear

> Forgets everything that was found. What still lasts is not told again.
Bulunan her şeyi unutur. Hâlâ süren yeniden söylenmez.

### boundsOf

> Where what was found stands in its window, or nil where it is gone or never stood anywhere.
Bulunanın penceresinde nerede durduğu; gitmişse ya da hiçbir yerde durmadıysa nil.

### boundsOf finding

> The finding.
Bulgu.

### settled

> What the diagnostics found, once they have had the time to look at the screen as it stands: `#expect(await findings.settled().isEmpty)`.
Ekrana durduğu hâliyle bakacak kadar zaman geçtikten sonra tanılamanın buldukları: `#expect(await findings.settled().isEmpty)`.

## PantrixFinding

> Something the diagnostics found on a running screen.
Tanılamanın çalışan bir ekranda bulduğu bir şey.

### check

> What was looked for.
Neyin arandığı.

### message

> What is wrong, and what to do about it.
Neyin yanlış olduğu ve ne yapılacağı.

### values

> The numbers and the names the message is made of.
İletinin kurulduğu sayılar ve adlar.

### component

> The component, by its name, or nil where it is the theme.
Bileşen, adıyla; bulunan temadaysa nil.

### values

> The numbers and the names the message is made of, for a tool that reads them.
İletinin kurulduğu sayılar ve adlar, onları okuyan bir araç için.

## PantrixCheck

> What the diagnostics of a running screen look for.
Çalışan bir ekranın tanılamasının ne aradığı.

### duplicateTestTag

> Two views of a screen carry one automation tag.
Bir ekranın iki görünümü aynı otomasyon etiketini taşıyor.

### lowContrast

> A text or a mark is hard to tell from what it stands on.
Bir yazı ya da işaret, üstünde durduğundan zor ayırt ediliyor.

### smallTouchTarget

> A control has less room than a finger needs.
Bir kontrolün, bir parmağa gerekenden az yeri var.

### missingName

> A control has a blank name, and a screen reader says nothing for it.
Bir kontrolün adı boş ve ekran okuyucu onun için bir şey söylemiyor.

### noStringsForLanguage

> The theme's language has no words of its own, and the components speak English in it.
Temanın dilinin kendi sözleri yok ve bileşenler o dilde İngilizce konuşuyor.

### shadowedShortcut

> A shortcut never runs, because a view around it has the same one.
Bir kısayol hiç çalışmıyor, çünkü çevresindeki bir görünümde aynısı var.

### graphCycle

> A graph's links run in a circle.
Bir grafiğin bağları döngüye giriyor.

## PantrixContrastPair

> Two colours a component draws the one of on the other.
Bir bileşenin, birini ötekinin üstüne çizdiği iki renk.

### background

> The colour it stands on.
Üstünde durduğu renk.

### foreground

> The colour it is drawn in.
Çizildiği renk.

### need

> How far apart the two have to be.
İkisinin birbirinden ne kadar ayrılması gerektiği.

### what

> What is drawn, in a word.
Neyin çizildiği, tek sözcükle.

> What is drawn, in a word: `label`.
Neyin çizildiği, tek sözcükle: `label`.

## PantrixContrastNeed

> How far apart two colours have to be, by what is drawn in the one on the other (WCAG 2.2, 1.4.3 and 1.4.11).
Biri ötekinin üstüne çizilen iki rengin, ne çizildiğine göre birbirinden ne kadar ayrılması gerektiği (WCAG 2.2, 1.4.3 ve 1.4.11).

### text

> Text of the usual sizes: 4.5 to 1.
Olağan boylardaki yazı: 4,5'e 1.

### largeText

> Text of 24 points and more, or 19 in bold: 3 to 1.
24 punto ve üstü, ya da kalınsa 19 punto ve üstü yazı: 3'e 1.

### mark

> The mark or the edge a control is told by: 3 to 1.
Bir kontrolün tanındığı işaret ya da kenar: 3'e 1.

### ratio

> The least contrast that is enough.
Yeterli olan en düşük karşıtlık.

## View.checkContrast

> Has the theme's diagnostics measure the colours a component draws in.
Bir bileşenin çizerken kullandığı renkleri temanın tanılamasına ölçtürür.

### component

> The component's name.
Bileşenin adı.

### pairs

> Gives the colours, and is asked only while the diagnostics are on.
Renkleri verir; yalnızca tanılama açıkken sorulur.

## View.checkName

> Has the theme's diagnostics report a control whose name is blank for a second and a half.
Adı bir buçuk saniye boş kalan bir kontrolü temanın tanılamasına bildirtir.

### name

> What a screen reader calls it, or nil where it is not asked to have a name.
Ekran okuyucunun onu andığı ad; bir adı olması istenmiyorsa nil.

## View.checkGraphCycles

> Has the theme's diagnostics report the links of a graph that run in a circle.
Bir grafiğin döngüye giren bağlarını temanın tanılamasına bildirtir.

### cycles

> The links that close a circle, each written as a person reads it.
Bir döngüyü kapatan bağlar, her biri bir insanın okuyacağı gibi yazılmış.

## View.checkTouchTarget

> Has the theme's diagnostics report a control that is pressed in less than a finger needs, for one that takes no more room than it draws and is pressed a little beyond it.
Bir parmağa gerekenden azında basılan bir kontrolü temanın tanılamasına bildirtir; çizdiğinden çok yer kaplamayan ve biraz dışından da basılan bir kontrol için.

### beyond

> How far beyond its own edges the control may be pressed, on each side.
Kontrolün, her yanda kendi kenarlarının ne kadar ötesinden basılabildiği.

## contrastRatio

> How far a colour stands out from what it is drawn on, as WCAG 2.2 measures it.
Bir rengin, üstüne çizildiğinden ne kadar ayrıldığı; WCAG 2.2'nin ölçtüğü gibi.

> It runs from 1, for a colour on itself, to 21, for black on white. Text is read at 4.5 and more; large text and the mark of a control, as a checkbox's box, at 3 and more. A `foreground` that lets the background through is measured as it is drawn, laid over `background`; the `background` is measured as it is given.
Kendi üstündeki bir renk için 1'den, beyaz üstünde siyah için 21'e uzanır. Yazı 4,5 ve üstünde, büyük yazı ve bir onay kutusunun kutusu gibi bir kontrolün işareti 3 ve üstünde okunur. Arkasını gösteren bir `foreground` çizildiği gibi, `background`'ın üstüne serilmiş hâliyle ölçülür; `background` ise verildiği gibi ölçülür.

### foreground

> The colour of the text or the mark.
Yazının ya da işaretin rengi.
