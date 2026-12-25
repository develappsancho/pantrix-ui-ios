## PantrixSnackbarHost

> Puts the snackbars of a state on the screen: short messages about what the app has just done, each with at most one action, one at a time.
Bir durumun snackbar'larını ekrana getirir: uygulamanın az önce yaptığı şeyi söyleyen kısa mesajlar, her biri en fazla bir eylemle, teker teker.

> Put the host over the app, as the last child of a `ZStack` that fills the window; `PantrixScaffold`, given the state, does that itself. The host fills the room it is given, places each snackbar in it by the style, and leaves every press beside a snackbar to what is under it. A snackbar is swiped away to either side, and stays while a finger or a pointer is on it.
Sunucuyu uygulamanın üstüne, pencereyi dolduran bir `ZStack`'in son çocuğu olarak koy; durum verilen `PantrixScaffold` bunu kendisi yapar. Sunucu kendisine verilen yeri doldurur, her snackbar'ı orada stile göre yerleştirir ve bir snackbar'ın yanındaki her basışı altındakine bırakır. Snackbar iki yandan birine kaydırılarak gönderilir; üstünde bir parmak ya da imleç varken kalır.

### colors

> The colours of every snackbar this host shows, where they are not their tones'.
Bu sunucunun gösterdiği her snackbar'ın renkleri, tonlarınınki kullanılmayacaksa.

### state

> The snackbars to show: its `show` asks for one.
Gösterilecek snackbar'lar: biri onun `show`'u ile istenir.

### style

> This host's own changes to the theme's `PantrixSnackbarStyle`.
Bu sunucunun, temanın `PantrixSnackbarStyle`'ında yaptığı değişiklikler.

## PantrixSnackbarState

> The snackbars an app asks for: one on the screen at a time, the others waiting their turn in the order they were asked for.
Bir uygulamanın istediği snackbar'lar: ekranda teker teker, ötekiler istendikleri sırayla bekler.

> A `PantrixSnackbarHost` puts them on the screen. Keep one state for the part of the app one host covers, usually the whole of it, so that snackbars from any screen queue behind each other.
Onları ekrana bir `PantrixSnackbarHost` getirir. Bir sunucunun kapsadığı uygulama parçası için, çoğunlukla uygulamanın tamamı için, tek bir durum tut: böylece hangi ekrandan istenirse istensin snackbar'lar birbirinin arkasında sıraya girer.

> Makes one with nothing to show.
Gösterecek bir şeyi olmayan bir durum oluşturur.

### current

> The snackbar on the screen, or nil.
Ekrandaki snackbar ya da nil.

### show

> Shows a snackbar once the ones asked for before it have left, and tells how it left.
Kendisinden önce istenenler gidince bir snackbar gösterir ve onun nasıl gittiğini söyler.

> Cancelling the task that asked for it takes the snackbar away, or drops it before its turn.
Onu isteyen task'ı iptal etmek snackbar'ı kaldırır; sırası gelmemişse snackbar hiç gösterilmez.

### show actionLabel

> A short verb for the one thing the person can do about it, or nil.
Kullanıcının bu konuda yapabileceği tek şey için kısa bir fiil ya da nil.

### show closeButton

> Whether the snackbar has a close button: one that stays until it is dismissed has it unless told not to.
Snackbar'ın kapatma düğmesi olup olmadığı: kapatılana kadar kalan bir snackbar'da, başkası söylenmedikçe vardır.

### show duration

> How long the snackbar stays when nobody acts on it: `short`, or until it is dismissed where it has an action, unless given. A few seconds are too few for some people to reach an action.
Kimse bir şey yapmadığında snackbar'ın ne kadar kaldığı: verilmezse `short`, eylemi varsa kapatılana kadar. Birkaç saniye, bazı insanların bir eyleme ulaşmasına yetmez.

### show message

> What happened, in a short sentence.
Ne olduğu, kısa bir cümleyle.

### show tagKey

> The snackbar's automation key: it is `Snackbar_<tagKey>`. Without one it has no tag.
Snackbar'ın otomasyon anahtarı: snackbar `Snackbar_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### show tone

> What the snackbar tells the person.
Snackbar'ın kullanıcıya ne söylediği.

## PantrixSnackbarData

> A snackbar on the screen or waiting for its turn: what it says, and a way for the app to take it away.
Ekrandaki ya da sırasını bekleyen bir snackbar: ne söylediği ve uygulamanın onu kaldırmasının yolu.

### message

> What the snackbar says.
Snackbar'ın söylediği.

### actionLabel

> The action's label, or nil for a snackbar without one.
Eylemin etiketi; eylemi olmayan bir snackbar için nil.

### duration

> How long it stays when nobody acts on it.
Kimse bir şey yapmadığında ne kadar kaldığı.

### closeButton

> Whether it has a close button.
Kapatma düğmesi olup olmadığı.

### tone

> What it tells the person.
Kullanıcıya ne söylediği.

### tagKey

> Its automation key: the snackbar is `Snackbar_<tagKey>`, its action `SnackbarAction_<tagKey>` and its close button `SnackbarClose_<tagKey>`.
Otomasyon anahtarı: snackbar `Snackbar_<tagKey>`, eylemi `SnackbarAction_<tagKey>`, kapatma düğmesi `SnackbarClose_<tagKey>` olur.

### dismiss

> Takes the snackbar away: `show` answers `dismissed`. It does nothing once the snackbar has left.
Snackbar'ı kaldırır: `show`, `dismissed` döndürür. Snackbar gittikten sonra bir şey yapmaz.

## PantrixSnackbarTone

> What a snackbar tells the person: one of the theme's colour roles, which also decides its icon and how it is announced.
Bir snackbar'ın kullanıcıya ne söylediği: temanın renk rollerinden biri; ikonunu ve nasıl duyurulduğunu da belirler.

### success

> Something that worked: saved, sent, uploaded.
Başarılı olan bir şey: kaydedildi, gönderildi, yüklendi.

### neutral

> Something the app did: a grey bar, without an icon.
Uygulamanın yaptığı bir şey: ikonsuz, gri bir bar.

## PantrixSnackbarDuration

> How long a snackbar stays when the person does nothing with it.
Kullanıcı bir şey yapmadığında bir snackbar'ın ne kadar kaldığı.

### short

> Four seconds.
Dört saniye.

### long

> Ten seconds.
On saniye.

### untilDismissed

> Until the person acts on it or closes it, or the app takes it away.
Kullanıcı eylemine basana ya da onu kapatana, ya da uygulama onu kaldırana kadar.

## PantrixSnackbarResult

> How a snackbar left.
Bir snackbar'ın nasıl gittiği.

### actionPerformed

> The person pressed its action.
Kullanıcı eylemine bastı.

### dismissed

> Its time ran out, the person closed it, or the app took it away.
Süresi doldu, kullanıcı onu kapattı ya da uygulama onu kaldırdı.

## PantrixSnackbarPlacement

> Where a `PantrixSnackbarHost` shows its snackbars.
Bir `PantrixSnackbarHost`'un snackbar'larını nerede gösterdiği.

### top

> Along the top edge, in the middle.
Üst kenarda, ortada.

### bottomStart

> In the bottom corner a line of text starts at.
Bir yazı satırının başladığı alt köşede.

### bottomCenter

> Along the bottom edge, in the middle.
Alt kenarda, ortada.

### bottomEnd

> In the bottom corner a line of text ends at.
Bir yazı satırının bittiği alt köşede.

## PantrixSnackbarStyle

> Where a `PantrixSnackbarHost` shows its snackbars, and their geometry.
Bir `PantrixSnackbarHost`'un snackbar'larını nerede gösterdiği ve onların geometrisi.

> A style that sets what it is given of `placement`, `shape`, `maxWidth`, `minHeight`, `margin` and `elevation`.
Şunlardan verilenleri belirleyen bir stil: `placement`, `shape`, `maxWidth`, `minHeight`, `margin` ve `elevation`.

### placement

> Where the host shows its snackbars: along the top edge.
Sunucunun snackbar'larını nerede gösterdiği: üst kenarda.

### shape

> The snackbar's corners.
Snackbar'ın köşeleri.

### maxWidth

> The widest a snackbar gets. In a narrower host it spans the host, less the margin.
Bir snackbar'ın en çok genişliği. Daha dar bir sunucuda, kenar boşluğu dışında sunucunun bütün enini kaplar.

### minHeight

> The height of a snackbar whose message fits on one line.
Mesajı tek satıra sığan bir snackbar'ın yüksekliği.

### margin

> What is kept clear between a snackbar and the host's edges, inside the window's safe area.
Bir snackbar'la sunucunun kenarları arasında, pencerenin güvenli alanının içinde boş bırakılan yer.

### elevation

> How high the snackbar floats over the app, which is how large its shadow is.
Snackbar'ın uygulamanın ne kadar üstünde durduğu, yani gölgesinin ne kadar büyük olduğu.

## PantrixSnackbarColors

> What the snackbars of a `PantrixSnackbarHost` are painted with, for a host that does not take their tones' colours: a colour that is set is used on every snackbar of the host, and one that is left out stays the tone's.
Tonlarının renklerini almayan bir sunucu için, bir `PantrixSnackbarHost`'un snackbar'larının boyandığı renkler: verilen renk sunucunun her snackbar'ında kullanılır, verilmeyen tonunki kalır.

### container

> The snackbar's fill: the `color` of its tone's role.
Snackbar'ın dolgusu: tonunun rolünün `color`'ı.

### content

> The message, the icon, the action's label and the cross: what the theme pairs with `container`, or the `onColor` of the tone's role.
Mesaj, ikon, eylemin etiketi ve çarpı: temanın `container`'la eşlediği renk ya da tonun rolünün `onColor`'ı.
