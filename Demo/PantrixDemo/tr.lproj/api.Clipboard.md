## PantrixClipboard

> The clipboard the components copy to and read from.
Bileşenlerin kopyaladığı ve okuduğu pano.

### traits

> What the clipboard can do.
Panonun neler yapabildiği.

### copyText

> Puts a text on it, and gives whether it was put there.
Panoya bir metin koyar ve konup konmadığını verir.

### readText

> The text on it, or nil where there is none.
Panodaki metin; metin yoksa nil.

> iOS asks the person whether the app may paste, unless they pressed the system's own Paste.
iOS, sistemin kendi Yapıştır düğmesine basılmadıysa, uygulamanın yapıştırıp yapıştıramayacağını kullanıcıya sorar.

## EnvironmentValues.pantrixClipboard

> The clipboard the components use: the device's own, unless a test or an app gives another.
Bileşenlerin kullandığı pano: bir test ya da uygulama başkasını vermedikçe cihazın kendi panosu.

## PantrixSystemClipboard

> The device's own clipboard.
Cihazın kendi panosu.

### traits

> What iOS's clipboard can do.
iOS'un panosunun neler yapabildiği.

### copyText

> Puts a `text` on the device's clipboard.
Cihazın panosuna bir `text` koyar.

### readText

> The text on the device's clipboard.
Cihazın panosundaki metin.

## PantrixClipboardTraits

> What a clipboard can do.
Bir panonun neler yapabildiği.

### announcedBySystem

> Whether the system itself tells that something was copied. iOS does not.
Bir şeyin kopyalandığını sistemin kendisinin söyleyip söylemediği. iOS söylemez.

### readable

> Whether a text can be read from it.
Panodan bir metin okunup okunamadığı.

### writable

> Whether a text can be put on it.
Panoya bir metin konup konamadığı.

### announcedBySystem

> Whether the system itself tells the person that something was copied.
Bir şeyin kopyalandığını kullanıcıya sistemin kendisinin söyleyip söylemediği.

## View.onPaste

> Runs something with the text that is pasted by a keyboard's `⌘V` while the view or something in it has the focus. A text field that has the focus takes the text itself.
Odak görünümde ya da içindeki bir şeydeyken klavyenin `⌘V`'siyle yapıştırılan metinle bir iş çalıştırır. Odaktaki bir metin alanı metni kendisi alır.

### enabled

> Whether a paste is heard.
Yapıştırmanın duyulup duyulmadığı.

### perform

> Takes the text.
Metni alır.

## PantrixShareSheet

> Hands a text to another app, or files with a text beside them.
Başka bir uygulamaya bir metin verir, ya da yanında bir metinle dosyalar.

### share

> Shows the sheet, and gives how it ended.
Sayfayı gösterir ve nasıl sonuçlandığını verir.

### share text

> What is shared.
Paylaşılan.

### share title

> What it is about: a mail's subject. Nil for none.
Neyle ilgili olduğu: bir e-postanın konusu. Hiçbiri için nil.

### takesFiles

> Whether the sheet hands files over: the system's does. Where it does not, a screen offers to keep the file instead, with `pantrixFileSaver`.
Sheet'in dosya verip vermediği: sisteminki verir. Vermeyende bir ekran bunun yerine, `pantrixFileSaver` ile dosyayı saklamayı önerir.

### share files

> Shows the sheet with files, those the app made itself among them, and gives how it ended: failed too where the sheet takes none.
Sheet'i, uygulamanın kendi yaptıkları da olabilen dosyalarla gösterir ve nasıl bittiğini verir: dosya almayan bir sheet'te de başarısız.

> Each app takes the files, the text or both, as it is made to.
Her uygulama nasıl yapıldıysa öyle alır: dosyaları, metni ya da ikisini.

> What is shared, one at the least.
Paylaşılan; en az bir tane.

### share files text

> What is said beside them, or nil for nothing.
Yanlarında ne söylendiği, ya da hiçbir şey için nil.

### share files title

> What they are about: a mail's subject. Nil for none.
Ne hakkında oldukları: bir postanın konusu. Hiçbiri için nil.

## EnvironmentValues.pantrixShareSheet

> What the components share with: the system's own sheet inside a theme, unless a test or an app gives another.
Bileşenlerin paylaşırken kullandığı: bir temanın içinde, bir test ya da uygulama başkasını vermedikçe sistemin kendi sayfası.

## PantrixShareResult

> How sharing something ended.
Bir şeyi paylaşmanın nasıl sonuçlandığı.

### shared

> It was handed to another app.
Başka bir uygulamaya verildi.

### cancelled

> The person closed the sheet.
Kullanıcı sayfayı kapattı.

### failed

> It could not be shared.
Paylaşılamadı.
