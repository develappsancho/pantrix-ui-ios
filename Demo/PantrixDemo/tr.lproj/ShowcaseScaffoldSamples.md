Uygulamanın kabuğunun dışında duran bir ekran: giriş, kayıt, şifre sıfırlama, bir davet, bir karşılama, bulunamayan bir sayfa. Bir yanda vitrin durur, bir resim, bir söz ya da slaytlar; öbür yanda form. Dar bir yerde yalnızca form kalır. Bu sayfadaki ekranlar kenarlı bir yüzeyin içindedir; kartın pencere seçicisiyle aynı ekranın dar ve geniş hâli görülür.

- **Vitrin.** `showcase` scaffold `showcaseFrom` kadar genişleyince formun yanında durur, varsayılanı Expanded; `showcaseSide` hangi yanda duracağını söyler. Daha dar bir yerde hiç kurulmaz: slaytları dönmez, resimleri yüklenmez. Scaffold pencereye değil kendi genişliğine bakar.
- **Vitrinin zemini.** `showcaseBackground` vitrini kenarlarına kadar doldurur, bir resim ya da bir renk geçişi, durum çubuğunun ve ana ekran göstergesinin altına kadar; `showcase`'in tuttukları onlardan kaçınır. `scrim` zemini, üstündeki yazı okunsun diye koyulaştırır. Vitrin kendi renkleriyle çizilir (`PantrixShowcaseScaffoldColors`).
- **Form.** `content` formdur, tarafının ortasında ve stilin `formMaxWidth`'inden geniş değil. `header` üstünde durur, bir başlık; `footer` altında, bir kayıt yolu. `formLayout` üçünü tarafın yüksekliğinin ortasında bir arada ya da ayrı tutar: başlık yukarıda, alt kısım dipte.
- **Bar'lar.** `topBar` form tarafının üstünde boydan boya bir satırdır, başında logo, sonunda dil; `bottomBar` dibinde bir satır, bir telif satırı. Form aralarında kaydıkça yerlerinde kalırlar. Vitrin gösterilmediğinde her bar'ı formdan bir çizgi ayırır; içi boş bir bar yer kaplamaz. Forma ve çevresindekilere vitrinin gösterilip gösterilmediği söylenir (`showcaseShown`): vitrinin geniş pencerede taşıdığı logo dar pencerede üst bar'ın başına geçer.
- **Çerçeve.** `frame: .adaptive` ile Large'dan itibaren scaffold, `backdrop`'un ortasında bir karttır; vitrinsiz bir kart formun genişliğinde ve tuttukları kadar uzundur. Daha dar pencerede ve `.edge` ile her genişlikte pencerenin kenarlarına uzanır.
- **Katlanabilir.** Dikey bir katlanma yerinde vitrin bir yarıda, form öbür yarıdadır; ikisi katlanma yerinde buluşur. Yatay bir katlanma yerinde yalnızca form kalır.
- **Paylar ve klavye.** Scaffold kabuğun dışında durduğu için pencerenin güvenli alanına kendisi uyar. Yalnızca form tarafı kayar; klavyenin üstünde biter, odak alan alan görünür kalır.
- **Hatırladıkları.** Form, düzen ne olursa olsun aynı görünüm olarak kalır: bir alana yazılan, telefon yan çevrilince ya da pencere karta dönecek kadar genişleyince yerinde durur. Bir slaytın yeri, vitrin gösterildikçe korunur.
- **VoiceOver, olay ve etiketler.** `title` çizilmez: VoiceOver'a ekranın adıdır. Form, vitrin nerede durursa dursun önce okunur. `tagKey` verilen ekran her açılışında bir `show` olayı bildirir; içine konanlar `PantrixTestScope(tagKey)` içindedir.

## ShowcaseScaffoldAdmin: Bir yönetim panelinin girişi
Bir yönetim panelinin giriş ekranı. Vitrin lacivert ve kenardan kenaradır (`frame: .edge`): üstte logo, ortada bir müşterinin sözü, altta sayılar ve telif satırı. Form tarafının üst bar'ının sonunda dil menüsü durur (`topBar`); seçili dilin sonunda bir işaret vardır (`PantrixMenuItem`'ın `selected`'ı). Pencere seçicide "Kısa"ya ya da "Geniş"e geç: vitrin formun yanına gelir. "Dar"da vitrin gider; logo üst bar'ın başına, telif satırı alt bar'a (`bottomBar`) geçer, ikisi de vitrinin gösterilip gösterilmediğine bakar (`showcaseShown`), ve her bar'ı formdan bir çizgi ayırır. "Giriş yap" iki alan da dolunca açılır.

## ShowcaseScaffoldSlides: Slaytlı bir giriş
Vitrinde dönen slaytlar (`PantrixCarousel`): her biri bir başlık ve bir cümle. `showcaseFrom: .medium` ile vitrin 600 puntodan itibaren görünür, "Orta"da da. "Kitap"ta vitrin bir yarıda, form öbür yarıdadır ve katlanma yerinde buluşurlar; "Masa"da yalnızca form kalır. "Dar"da vitrin hiç kurulmaz: slaytları dönmez.

## ShowcaseScaffoldSignUp: Bir resmin üstünde kayıt
Bir resmin üstünde kayıt. Resmin yerinde bir renk geçişi durur: vitrinin zemini (`showcaseBackground`) ve kartın arkası (`backdrop`). Vitrin sondadır (`showcaseSide: .end`); `scrim: .bottom` altındaki yazı okunsun diye zemini aşağıya doğru koyulaştırır. Vitrin kartın içinde kendi köşeleriyle durur (`showcaseInset`). "Geniş"te düzen bir karttır, varsayılan `frame: .adaptive` onu Large'dan itibaren öyle çizer; "Kısa"da kenardan kenaradır.

## ShowcaseScaffoldReset: Şifre sıfırlama
Vitrinsiz bir ekran: yalnızca form. "Geniş"te form kendi genişliğinde bir karttır, zeminin ortasında; daha dar pencerede kenardan kenaradır. `footer` girişe dönmenin yoludur.

## ShowcaseScaffoldNotFound: Bulunamayan bir sayfa
Bulunamayan bir sayfa, `formLayout: .spread` ile: logo yukarıda, söz tarafın ortasında, yardım bağlantısı dibinde ve telif satırı alt bar'da (`bottomBar`). Vitrin temanın nötr renginde büyük bir "404"tür: verilen renk temanınsa, üstündeki yazının rengi de onunla gelir.
