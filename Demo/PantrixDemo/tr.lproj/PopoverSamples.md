Bir öğenin yanında açılan ve o öğe hakkında, öğenin kendisinin gösterebileceğinden fazlasını gösteren katman: bir durumun ne anlama geldiği, bir alanın ne beklediği, bir satır için birkaç kontrol. Scrim yoktur, sayfa çevresinde görünmeye devam eder; popover çapasının yanında durur ve içerik kaydıkça onunla birlikte yer değiştirir.

Popover'ın açık olup olmadığı uygulamanın durumudur ve `visible` ile bağlanır. Dışına basmak, Escape ve çapanın kaydırılıp görünmez olması onu false yapar; popover'ın içindeki bir kontrol, kendi `action`'ı yapmadıkça yapmaz. Dışarıya ilk basış yalnızca kapatır: altındaki şeye basılmış olmaz, bu yüzden çapaya basmak popover'ı kapatır ve yeniden açmaz.

Kapalı bir popover çapasından başka hiçbir şey çizmez: görünümde `visible` false iken durur ve temanın hareketiyle girer ve çıkar. Açıkken sayfadan çıkarılan popover hareketsiz, birden gider.

- **Başlık.** `title` popover'ın başında durur ve içerik kayarken yerinde kalır. Bir satırdan uzun her popover'a verilir.
- **İçerik.** `content` başlığın altında bir sütundur: bir metin, bir bağlantı, birkaç düğme.
- **Yön ve hiza.** `side` popover'ın çapanın hangi yanında açılacağını, `alignment` o yan boyunca nasıl hizalanacağını söyler: söylenmezse altta açılır ve çapaya ortalanır. İstenen yanda yer yoksa karşı yana geçer.
- **Pencerenin içinde.** Pencerenin kenarlarına, çubuklarına ve klavyeye stilin `margin`'inden fazla yaklaşmaz ve o yerden büyük olmaz: içeriği satır atlar, sığmayan başlığın altında kayar.
- **Kapatılamayan popover.** `dismissible: false` ile dışına basmak, Escape ve çapanın kaydırılıp görünmez olması onu kapatmaz: yalnızca içindeki bir şeyin kapattığı popover için.
- **Klavye.** Escape kapatır. Popover açılırken, altında yazılmakta olan alan klavyeyi bırakır; popover açıkken altındaki sayfa odak göstermez.
- **Renkler ve stil.** `colors` (`PantrixPopoverColors`) dolguyu, başlığın, içeriğin ve kenar çizgisinin rengini; `style` (`PantrixPopoverStyle`) köşeleri, genişlikleri, en çok yüksekliği, gölgeyi ve çapaya uzaklığı verir. Yalnızca verilen alanlar değişir, gerisi temanın kalır.
- **Boyut.** Stil başka bir şey söylemedikçe en çok 320 punto genişliğinde ve 320 punto yüksekliğindedir, köşeleri temanın orta köşesidir.
- **VoiceOver.** Popover açılırken başlığı okunur; başlık içeriğin başlığıdır. VoiceOver popover açıkken onun içinde kalır; çevresinde basılacak bir scrim olmadığı için onu çıkış hareketi kapatır.

## PopoverDetails: Bilgi
En yalın hâli: bir satırın yanındaki bilgi düğmesi popover'ı açar; içinde satır hakkında daha fazlası ve bir bağlantı var. Popover'ın açık olup olmadığı ekranın durumudur ve `visible` ona bağlıdır: popover'ın dışına basmak ve Escape onu false yapar. İçindeki bir kontrole basmak yapmaz: bağlantı popover'ı kendi `action`'ında kapatır.

Kartın "Son olay" satırı en son ne olduğunu söyler. `onDismiss` kütüphanenin değil bu sayfanındır: kodun sonunda, bağın üstünde, popover'ın kendini kapattığını söyleyen birkaç satır.

## PopoverSideAndAlignment: Yön ve hiza
`side` popover'ın çapanın hangi yanında açılacağını, `alignment` o yan boyunca nasıl hizalanacağını söyler. Söylenmezse popover altta açılır ve çapaya ortalanır: `side: .bottom` ve `alignment: .center`.

Baş ve Son yazı yönüne göre değişir: soldan sağa bir düzende Baş soldur. Popover çapanın yanındayken (Baş ya da Son) hiza dikeydir: Baş üst kenarları, Son alt kenarları buluşturur.

İstenen yanda yer yoksa popover karşı yana geçer: Üst'ü seç ve düğme pencerenin üst kenarına yakınken aç. İki yanda da yer yoksa popover istenen yanda kalır ve pencerenin içine, çapanın üstüne kayar.

## PopoverAtTheEdge: Kenarda
Pencerenin bitiş kenarına yakın bir çapa. Popover çapasına ortalanır; çapa kenara yakınken ortalanan popover pencereden taşardı. Taşmaz: kenardan stilin `margin`'i kadar içeride kalacak şekilde kayar.

Ölçü kart değil, penceredir. Kartın yanında popover'a yer kalacak kadar geniş bir pencerede, bir iPad'inki gibi, popover kaymaz ve düğmeye ortalanır.

## PopoverBesideAField: Alanın yanında
Bir alanın ne beklediğini söyleyen popover. Çapa alanın tamamıdır: popover alanın altında, `alignment: .end` ile sonuna hizalı açılır. Açan, alanın sonundaki bilgi düğmesidir.

Popover açıkken altındaki sayfa odak göstermez: alana yazarken açarsan klavye gider ve alan durgun çizilir. Popover kapanınca ikisi de geri gelir.

## PopoverConfirm: Onay
Küçük bir onay: bir dialog yerine, işin başladığı düğmenin yanında. İçinde bir cümle ve iki düğme var; her düğme popover'ı kendi `action`'ında kapatır.

Güvenli seçenek, "Vazgeç", göz için de VoiceOver için de önce gelir. `alignment: .start` popover'ı düğmenin başına hizalar.

## PopoverRequiredChoice: Seçmek zorunlu
`dismissible: false`: dışına basmak ve Escape bir şey yapmaz, VoiceOver'ın çıkış hareketi de yapmaz. Kapatması gereken şey içindedir: çıkış iki düğmedir. `dismissible` yalnızca böyle, içindeki bir şeyin kapattığı bir popover için false yapılır.

`visible` duruma olduğu gibi bağlıdır, duyulacak bir kapanış yoktur: bu popover onu hiçbir zaman false yapmaz.

## PopoverLongContent: Uzun içerik
Otuz satır stilin en çok yüksekliğine (`PantrixPopoverStyle`'ın `maxHeight`'ı) sığmaz: popover o yükseklikte kalır, başlık yerinde durur ve içerik altında kayar.

Pencerede bundan az yer varsa popover yalnızca o yer kadar yüksektir ve içeriği aynı şekilde kayar.

## PopoverOwnStyle: Kendi stili
`style` yalnızca bu popover'ın geometrisini değiştirir: `PantrixPopoverStyle`'ın verilen alanları değişir, gerisi temanın stilinden gelir. Burada popover en çok 220 punto genişliğindedir ve metin o genişlikte satır atlar; köşeleri temanın büyük köşesidir (`shape: .large`) ve çapasından 16 punto uzakta durur.

Çapaya uzaklık (`gap`) temanın yoğunluğuyla ölçeklenir; en çok genişlik ve köşeler ölçeklenmez.

## PopoverSideBySide: Yan yana popover'lar
Yan yana birkaç popover açan bir süzgeç satırı: `passesPresses: true` ile dışarı basış popover'ı kapatır ve bastığı şeye de ulaşır. "Tarih" açıkken "Durum"a bas: tek basışta birinden ötekine geçer. Verilmezse ilk basış yalnızca kapatır, ikincisi açar.

## PopoverOwnColors: Kendi renkleri
`colors` popover'a temanın değil, verilen renkleri verir: burada temanın hiçbir rolünde olmayan, uygulamanın kendi moru. `PantrixPopoverColors`'ın yalnızca verilen alanları değişir, gerisi temanın kalır.

`content` içindekilerin rengidir: rengi olmayan metin ve ikon onunla yazılır, aralarındaki çizgi onun bir payıdır, başlık da başka bir renk verilmedikçe odur. Dolgu temanın bir rolünün rengiyse, `theme.colors.info.container` gibi, hepsi kendiliğinden o rolün eş rengini alır.

## PopoverInTheOtherTheme: Başka temadaki bir bölümde
Sayfanın tersi renkte bir bölüm ve içinden açılan bir popover. Bölüm ikinci bir temadır (`PantrixTheme(darkTheme:)`): açık sayfada koyu, koyu sayfada açık. Popover o temanın içinde çağrıldığı için onun renklerindedir: bütün pencerenin üstünde bir katmanda çizilse de çağrıldığı yerin temasını taşır.

## PopoverAdaptive: Dar pencerede sheet
`presentation: .adaptive`: dar bir pencerede popover alttan bir sheet olur, başlığı sheet'in başlığı, içeriği altında; daha geniş pencerede düğmenin yanında bir popover. Karttaki pencere seçicisinden "Dar" ile "Geniş" arasında geç. Popover'ın varsayılanı her pencerede, telefonunkinde de, `.popover`'dır: bir bilgi kutusu çoğu zaman yanında kalmalıdır.

## PopoverOwnRoom: Kendi boşluğu ve gölgesi
Popover'ın kendi iç boşluğu ve gölgesi (`PantrixPopoverStyle`'ın `padding` ve `shadow`'u): burada kenarın içinde 12 punto ve temanın gölge ölçeğinin büyük adımı, bir konsolun menüleri ve dialog'ları gibi. İçinde kendi listesi olan bir seçici daha az boşluk ister.
