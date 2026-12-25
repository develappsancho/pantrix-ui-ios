## PantrixFileDrop

> A zone that takes files: a press opens the system's picker, and files dragged from another app are dropped on it.
Dosya alan bir bölge: bir basış sistemin seçicisini açar, başka bir uygulamadan sürüklenen dosyalar üstüne bırakılır.

> The files that fit come to `onFiles`, and the ones that do not to `onRejected`, each with the reason. A screen reader is told how many of each there were.
Uyan dosyalar `onFiles`'a, uymayanlar her biri nedeniyle `onRejected`'a gelir. Ekran okuyucuya her birinden kaç tane olduğu söylenir.

### accept

> The kinds of file the zone takes.
Bölgenin aldığı dosya türleri.

### actionLabel

> The zone's second line: "or drop them here" in the reader's language unless given.
Bölgenin ikinci satırı: verilmezse okuyucunun dilinde "ya da buraya bırakın".

### colors

> The zone's own colours, in place of the theme's.
Bölgenin kendi renkleri, temanınkilerin yerine.

### dragOverLabel

> What the zone says while files are held over it.
Dosyalar üstünde tutulurken bölgenin ne söylediği.

### error

> Whether a file is missing or wrong: the edge and the supporting text turn to the danger role.
Bir dosyanın eksik ya da yanlış olup olmadığı: kenar ve yardım metni danger rolüne döner.

### label

> The zone's first line: "Choose files" in the reader's language unless given.
Bölgenin ilk satırı: verilmezse okuyucunun dilinde "Dosya seçin".

### maxSize

> The most bytes a file may have, or nil for any number.
Bir dosyanın en çok kaç bayt olabileceği ya da herhangi bir sayı için nil.

### multiple

> Whether it takes more than one at once.
Bir kerede birden fazla dosya alıp almadığı.

### onFiles

> Takes the files that fit.
Uyan dosyaları alır.

### onRejected

> Takes the files that do not, with the reason of each.
Uymayan dosyaları, her birinin nedeniyle alır.

### picker

> What a press opens: the screen's own `pantrixFilePicker` unless given.
Bir basışın açtığı: verilmezse ekranın kendi `pantrixFilePicker`'ı.

### style

> This zone's own changes to the theme's `PantrixFileDropStyle`.
Bu bölgenin, temanın `PantrixFileDropStyle`'ında yaptığı değişiklikler.

### supportingText

> Help under the zone, or the message while there is an error.
Bölgenin altındaki yardım metni ya da bir hata varken mesaj.

### tagKey

> The zone's automation key: the zone is `FileDrop_<tagKey>`. Without one it has no tag.
Bölgenin otomasyon anahtarı: bölge `FileDrop_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

## PantrixFileItem

> A file that was chosen, as a row: its name, its size or what went wrong with it, how far it is on its way, and a cross that takes it away.
Seçilmiş bir dosya, bir satır olarak: adı, boyutu ya da onda neyin ters gittiği, ne kadar ilerlediği ve onu kaldıran bir çarpı.

### error

> What went wrong, in place of the size, or nil.
Boyutun yerinde, neyin ters gittiği ya da nil.

### icon

> What stands before the name.
Adın önünde duran.

### name

> The file's name. A long one is cut in its middle, so that its extension is seen.
Dosyanın adı. Uzun bir ad, uzantısı görünsün diye ortasından kısaltılır.

### onRemove

> Takes the file away, or nil for a row without a cross.
Dosyayı kaldırır ya da çarpısı olmayan bir satır için nil.

### progress

> How much of the file is there, from 0 to 1, or nil for no line that shows it.
Dosyanın ne kadarının geldiği, 0'dan 1'e, ya da bunu gösteren bir çizgi olmaması için nil.

### size

> How many bytes the file has, or nil where it is not known.
Dosyanın kaç bayt olduğu ya da bilinmiyorsa nil.

### style

> This row's own changes to the theme's `PantrixFileItemStyle`.
Bu satırın, temanın `PantrixFileItemStyle`'ında yaptığı değişiklikler.

### tagKey

> The row's automation key: the row is `FileItem_<tagKey>`, and its cross `FileItem_<tagKey>.IconButton_remove`.
Satırın otomasyon anahtarı: satır `FileItem_<tagKey>`, çarpısı `FileItem_<tagKey>.IconButton_remove` adını alır.

## PantrixFileDropStyle

> `PantrixFileDrop`'s geometry.
`PantrixFileDrop`'un geometrisi.

> A style that sets what it is given of `shape`, `minHeight`, `padding`, `borderWidth`, `dashLength`, `dashGap`, `iconSize` and `gap`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `minHeight`, `padding`, `borderWidth`, `dashLength`, `dashGap`, `iconSize` ve `gap`.

### shape

> The zone's shape.
Bölgenin şekli.

### minHeight

> The least the zone is tall.
Bölgenin en az yüksekliği.

### padding

> The room round what the zone says.
Bölgenin söylediklerinin çevresindeki boşluk.

### borderWidth

> How thick the zone's dashed edge is.
Bölgenin kesik kenarının kalınlığı.

### iconSize

> The width and height of the icon.
İkonun genişliği ve yüksekliği.

### gap

> The room between the icon and the words, and between their two lines.
İkon ile sözler ve sözlerin iki satırı arasındaki boşluk.

## PantrixFileDropColors

> What a `PantrixFileDrop` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanın renklerini almayan bir `PantrixFileDrop`'un boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> Colours that set what they are given of `container`, `content`, `action`, `border`, `overContainer`, `overContent`, `overBorder`, `error` and `supporting`.
`container`, `content`, `action`, `border`, `overContainer`, `overContent`, `overBorder`, `error` ve `supporting`'den verilenleri belirleyen renkler.

### container

> The zone's fill: the theme's `surface`.
Bölgenin dolgusu: temanın `surface` rengi.

### content

> The icon's and the first line's colour: the theme's `textPrimary`, or the colour that reads on a `container` that is given.
İkonun ve ilk satırın rengi: temanın `textPrimary` rengi ya da verilen bir `container`'ın üstünde okunan renk.

### action

> The second line's colour: the theme's `primary`.
İkinci satırın rengi: temanın `primary` rengi.

### overContainer

> The fill while files are held over the zone: the primary role's `container`.
Dosyalar bölgenin üstünde tutulurken dolgu: primary rolünün `container` rengi.

### overContent

> The icon's and the words' colour then.
O sırada ikonun ve sözlerin rengi.

### overBorder

> The edge's colour then: the theme's `primary`.
O sırada kenarın rengi: temanın `primary` rengi.

### error

> The edge's and the message's colour while there is an error: the theme's `danger`.
Bir hata varken kenarın ve mesajın rengi: temanın `danger` rengi.

### supporting

> The help's colour under the zone: the theme's `textSecondary`.
Bölgenin altındaki yardım metninin rengi: temanın `textSecondary` rengi.

## PantrixFileItemStyle

> `PantrixFileItem`'s geometry.
`PantrixFileItem`'ın geometrisi.

> A style that sets what it is given of `shape`, `minHeight`, `horizontalPadding`, `verticalPadding`, `borderWidth`, `iconSize`, `gap` and `progressHeight`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `minHeight`, `horizontalPadding`, `verticalPadding`, `borderWidth`, `iconSize`, `gap` ve `progressHeight`.

### shape

> The row's shape.
Satırın şekli.

### minHeight

> The least the row is tall.
Satırın en az yüksekliği.

### horizontalPadding

> The room at the row's sides.
Satırın yanlarındaki boşluk.

### verticalPadding

> The room over and under what the row says.
Satırın söylediklerinin üstündeki ve altındaki boşluk.

### borderWidth

> How thick the row's edge is.
Satırın kenarının kalınlığı.

### iconSize

> The width and height of the file's icon.
Dosyanın ikonunun genişliği ve yüksekliği.

### gap

> The room between the icon, the words and the cross.
İkon, sözler ve çarpı arasındaki boşluk.

### progressHeight

> How thick the line that shows the progress is.
İlerlemeyi gösteren çizginin kalınlığı.

## PantrixRejectedFile

> A file a `PantrixFileDrop` did not take, and why.
Bir `PantrixFileDrop`'un almadığı bir dosya ve nedeni.

### file

> The file.
Dosya.

### reason

> Why it was not taken.
Neden alınmadığı.

## PantrixFileRejection

> Why a `PantrixFileDrop` did not take a file.
Bir `PantrixFileDrop`'un bir dosyayı neden almadığı.

### type

> It is of a kind the zone does not take.
Bölgenin almadığı bir türdendir.

### size

> It is larger than the zone takes.
Bölgenin aldığından büyüktür.

### count

> The zone takes one file, and this was another.
Bölge tek bir dosya alır, bu ise fazlasıydı.

## PantrixFile

> A file a person gave the app, or one the app made: its name, its size, its kind, and what is in it.
Bir kişinin uygulamaya verdiği ya da uygulamanın oluşturduğu bir dosya: adı, boyutu, türü ve içindekiler.

> What is in it is read only when it is asked for: a list of files shows their names and sizes without holding them.
İçindekiler yalnızca istendiğinde okunur: bir dosya listesi, içlerini tutmadan adlarını ve boyutlarını gösterir.

> Makes a file of what the app has.
Uygulamanın elindekinden bir dosya oluşturur.

### data

> What is in it.
İçindekiler.

### mimeType

> Its kind: what its extension says unless given.
Türü: verilmezse uzantısının söylediği.

### name

> The file's name with its extension.
Dosyanın uzantısıyla birlikte adı.

> Makes a file of one on the disk. It is not read.
Diskteki bir dosyadan oluşturur. Dosya okunmaz.

### name

> Its name, where it is not the one it has there.
Oradaki adından başka olacaksa adı.

### url

> Where it is.
Nerede olduğu.

### size

> How many bytes it has, or nil where that is not known.
Kaç bayt olduğu ya da bilinmiyorsa nil.

### mimeType

> Its kind as MIME writes it: `application/pdf`.
MIME'ın yazdığı biçimde türü: `application/pdf`.

### url

> Where the file is on the disk, or nil for one the app made in memory.
Dosyanın diskte nerede olduğu ya da uygulamanın bellekte oluşturduğu bir dosya için nil.

### readBytes

> What is in the file.
Dosyanın içindekiler.

### name

> The file's name with its extension: `report.pdf`.
Dosyanın uzantısıyla birlikte adı: `report.pdf`.

## PantrixFileType

> A kind of file: a MIME type, either half of which may be `*`, and the extensions that say the same.
Bir dosya türü: iki yarısından biri `*` olabilen bir MIME türü ve aynı şeyi söyleyen uzantılar.

### extensions

> The extensions of such files, without their dots.
Böyle dosyaların uzantıları, noktaları olmadan.

### mimeType

> The kind: `application/pdf`, `image/*`.
Tür: `application/pdf`, `image/*`.

> The kind as MIME writes it: `image/*`.
MIME'ın yazdığı biçimde tür: `image/*`.

### any

> Every file.
Her dosya.

### images

> Pictures.
Görseller.

### videos

> Films.
Videolar.

### audio

> Sounds.
Sesler.

### pdf

> PDF documents.
PDF belgeleri.

### text

> Plain texts.
Düz metinler.

### accepts

> Whether a file is of this kind, by its MIME type or by its extension.
MIME türüne ya da uzantısına göre, bir dosyanın bu türden olup olmadığı.

## PantrixFilePicker

> Has a person choose files.
Bir kişiye dosya seçtirir.

### pick

> Shows a window to choose from, and gives what was chosen: nothing where the person closed it.
Seçim yapılacak bir pencere gösterir ve seçilenleri verir: kişi onu kapattıysa hiçbir şey.

> The system's window gives a copy of each file in the app's temporary folder, which stands there for a day at the least: an app that needs it longer keeps its own. A file that iOS cannot hand over is left out. Among a person's photos iOS shows every kind, whichever is asked for: `request.accepts(_:)` tells the ones that are.
Sistemin penceresi her dosyanın bir kopyasını uygulamanın geçici klasöründe verir; kopya en az bir gün orada durur, daha uzun gereken uygulama kendininkini saklar. iOS'un veremediği bir dosya dışarıda kalır. Kişinin fotoğrafları arasında iOS, hangi tür istenirse istensin hepsini gösterir: istenen türden olanları `request.accepts(_:)` söyler.

### pick request

> What may be chosen.
Neyin seçilebileceği.

## PantrixFilePickRequest

> What a person is asked to choose files by.
Bir kişiden dosya seçmesinin neye göre istendiği.

### accept

> The kinds of file that may be chosen, one at the least.
Seçilebilecek dosya türleri, en az bir tane.

### multiple

> Whether more than one may be chosen.
Birden fazlasının seçilip seçilemeyeceği.

### accept

> The kinds of file that may be chosen.
Seçilebilecek dosya türleri.

### accepts

> Whether a file is of a kind that may be chosen.
Bir dosyanın seçilebilecek bir türden olup olmadığı.

### imagesOnly

> Whether only pictures may be chosen: they are chosen from the person's photos.
Yalnızca görsellerin seçilip seçilemeyeceği: görseller kişinin fotoğraflarından seçilir.

## EnvironmentValues.pantrixFilePicker

> What the components choose files with: the system's own windows inside a theme, unless a test or an app gives another.
Bileşenlerin dosyaları neyle seçtiği: bir temanın içinde, bir test ya da bir uygulama başkasını vermedikçe sistemin kendi pencereleri.

## View.fileDropTarget

> Takes the files that are dropped on the view, from another app beside this one.
Bu uygulamanın yanındaki başka bir uygulamadan görünümün üstüne bırakılan dosyaları alır.

### enabled

> Whether files are taken.
Dosyaların alınıp alınmadığı.

### onFiles

> Takes the files.
Dosyaları alır.

### onOver

> Told when something is dragged over the view and when it leaves.
Görünümün üstüne bir şey sürüklenince ve oradan ayrılınca haber verilir.
