Bir kişinin ya da bir şeyin resmi: bir fotoğraf, bir adın baş harfleri ya da ikisinin yerini tutan bir ikon. Bir liste satırında adın yanında, bir yorumun başında, bir profilin tepesinde durur.

Avatar çizilir, basılmaz. Bir profili açan avatar, basışı alan şeyin içine konur: bir düğmenin, bir liste satırının.

- **Baş harfler, ikon ya da hiçbiri.** `initials` verilirse onlar çizilir; verilmezse `icon`; ikisi de yoksa avatar tonunun rengiyle dolu, düz bir şekildir.
- **Fotoğraf.** Pantrix resim yüklemez. `image` bir yuvadır: uygulama resmi kendi yükleyicisiyle, kendi görsellerinden ya da kendi çizimiyle oraya koyar. Resim baş harflerin üstüne çizilir: yüklenirken ve yüklenemediğinde harfler görünür.
- **Altı ton.** `tone` avatarı temanın bir rolünün rengiyle doldurur; `colors` rol dışı bir renk verir. Ton tek başına bir şey söylemez: VoiceOver rengi değil `accessibilityLabel`'ı okur.
- **Boyut.** `size` avatarın genişliğini ve yüksekliğini verir; verilmezse stilinkidir, 40 punto. Baş harfler ve ikon avatarın bir payıdır: her boyutta oranını korur.
- **Şekil.** Avatar bir dairedir; `PantrixAvatarStyle(shape:)` köşelerini değiştirir.
- **Kenar ve kalınlık.** `PantrixAvatarColors(border:)` avatarın çevresine, resminin üstüne bir kenar çizer; kalınlığı stilin `borderWidth`'idir, 1 punto. Baş harfler temanın `label` kalınlığıyla yazılır; `PantrixAvatarStyle(initialsWeight:)` onları bir markanın işaretleri gibi daha kalın yazar.
- **Yazıldığı gibi.** Baş harfler büyük harfe çevrilmez. İlk iki harf tutulur, aralarındaki boşluklar atılır.
- **VoiceOver.** `accessibilityLabel` verilen avatar o adla, bir görsel olarak okunur. Nil verilen gizlenir: yanında adı yazan avatar için doğrusu budur. Baş harfler hiçbir zaman okunmaz.
- **Dynamic Type.** Baş harfler sistemin yazı boyutu büyütülünce de payını korur: avatar çevresindeki yazıyla birlikte büyümez.

## AvatarPlain: En yalın hâli
En az yazılan hâli: VoiceOver için bir etiket ve baş harfler. Tonu `.neutral`'dır, boyutu stilin boyutu.

Tek başına duran avatar adını `accessibilityLabel`'ından alır: VoiceOver onu "Ayşe Yılmaz" adında bir görsel olarak okur. "AY" harfleri okunmaz; onlar etiketin kısaltmasıdır.

## AvatarBesideAName: Bir adın yanında
Adının yanında duran avatarın etiketi yoktur: `accessibilityLabel: nil`. Ad yanında yazar; VoiceOver aynı adı iki kez okumaz ve avatar ondan gizlenir.

Baş harfler yazıldığı gibi çizilir, büyük harfe çevrilmez: son satırdaki "ik" küçük kalır.

## AvatarTones: Tonlar
`tone` avatarı temanın bir rolünün rengiyle doldurur ve harfleri o rengin üstünde okunan renkle yazar. Varsayılan `.neutral`'dır: hiçbir anlamı olmayan bir gri.

Avatar her tonda rolün dolu rengiyle çizilir, soluk `container` rengiyle değil: o renkte küçük bir daire açık bir sayfada kaybolur. Ton tek başına bir şey söylemez; bir rengin ne anlama geldiği yanındaki sözlerde yazmalıdır.

## AvatarSizes: Boyutlar
`size` avatarın genişliği ve yüksekliğidir: bir yorumda 24 punto, sık bir satırda 32, bir satırda 40, bir kartta 56, bir profilde 72.

Baş harfler avatarın onda dördü, ikon onda altısı kadardır: boyut ne olursa olsun oran aynı kalır, ayrı bir stil gerekmez.

## AvatarInitials: Baş harfler
Baş harfler yazıldığı gibi çizilir. Büyük harfe çevrilmez: `i` Türkçede `İ`, başka dillerde `I` olur ve avatar bir adı yanlış yazacak yer değildir. İlk avatara "ik" verildi, öyle kaldı.

Verilenin ilk iki harfi tutulur, aralarındaki boşluklar atılır: "Ayşe Yılmaz" verilen avatar "Ay", "D K" verilen "DK" yazar. Bir adın nasıl kısaltılacağını avatar değil, uygulama söyler: çizilecek harfleri o verir.

## AvatarPhoto: Sonradan gelen fotoğraf
Fotoğrafı sonradan gelen bir profil. `image` yuvası avatara baştan verilir, ama "Fotoğrafı yükle"ye basılana kadar hiçbir şey çizmez: o sırada baş harfler görünür. Fotoğraf gelince harflerin üstünü örter. Yer tutucusu saydam bir `AsyncImage`'ın yüklerken ya da hata verdiğinde yaptığı da budur.

Yuva avatarın boyutundadır ve onun şekline kesilir. Bu fotoğrafın eni boyundan fazladır: `contentMode: .fill` onu avatarı dolduracak kadar büyütür, kenardan taşan kesilir. Resmin kendi açıklaması okunmaz: avatarın `accessibilityLabel`'ı ikisinin yerine geçer.

## AvatarIconAndEmpty: İkonlu ve boş avatar
Baş harfi olmayan avatar `icon`'unu çizer: bir kişi, bir grup, bir şirket. İkon, harfler gibi, tonun üstünde okunan renkle çizilir.

İkincisine ne harf ne ikon verildi: tonunun rengiyle dolu, düz bir dairedir. Adını yine `accessibilityLabel`'ı söyler.

## AvatarRoundedShape: Köşeli avatar
Avatar, stili başka bir şekil söylemedikçe bir dairedir. `style` yalnızca bu avatarın stilini değiştirir: `PantrixAvatarStyle(shape:)` köşeleri temanın şekil ölçeğinin bir basamağına çeker. Burada bir klasörün ve bir şirketin avatarı `.medium` ile köşeli çizildi.

Yalnızca verilen alan değişir: boyut ve harflerin payı temanın stilinden gelir.

## AvatarTransparentLogo: Saydam bir logo
Bir yanı saydam olan resim altındakini gösterir. Böyle bir resim tek başına, baş harfsiz ve ikonsuz verilir: bu logonun arkasında yalnızca tonun rengi durur.

Logo bir çizimdir, bir `PantrixVector`. `image` yuvasında ona avatarın tamamı verilir; bir `icon` avatarın onda altısını kaplar.

## AvatarEdgeAndWeight: Kenar ve kalın harfler
Bir projenin işareti: bir kartın üstündeki resim, kartın kenar renginde bir kenarla yerini bulur. Kenarı `PantrixAvatarColors(border:)` verir ve resmin üstüne çizilir. Resmi olmayan proje baş harfiyle durur: burada `PantrixAvatarStyle(initialsWeight: .heavy)` ile, markanın işaretleri gibi kalın. İkisi de `.small` ile köşelidir.

## AvatarOwnColors: Kendi rengi
`colors` avatara bir tonun değil, verilen rengin dolgusunu verir: bir ekibin ya da bir etiketin kendi rengi gibi. İlk avatarın rengi temanın hiçbir rolünde yok; dolgusu da harflerinin rengi de verildi, çünkü temanın tanımadığı bir dolgunun üstünde neyin okunduğunu ancak veren bilir.

İkincisine yalnızca dolgu verildi ve o temanın kendi renklerinden biri, `success.container`. Harflerin rengi kendiliğinden temanın o dolguyla eşlediği renk olur.
