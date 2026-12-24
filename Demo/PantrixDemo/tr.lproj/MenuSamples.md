Bir öğenin eylemlerini o öğenin yanında açılan bir panelde listeler: bir "daha fazla" düğmesinin açtığı liste, bir satırın eylemleri. Scrim yoktur, sayfa çevresinde görünmeye devam eder; panel çapasının yanında durur ve içerik kaydıkça onunla birlikte yer değiştirir. Bir telefonunki kadar dar bir pencerede aynı satırlar alttan bir sheet'te gelir.

Menünün açık olup olmadığı uygulamanın durumudur ve `visible` ile bağlanır. Menü onu bir satır seçilince, dışına basılınca, Escape'le ve çapası kaydırılıp görünmez olunca false yapar. Seçilen satırın `action`'ı menü kapatıldıktan sonra çalışır: satır yalnızca ne yaptığını söyler, menüyü kapatmayı düşünmez. Dışarıya ilk basış yalnızca kapatır: altındaki şeye basılmış olmaz.

- **Satırlar.** `PantrixMenuItem` bir etiket, önünde bir simge (`icon`), sonunda bir kısayol (`shortcut`) ve altında ikinci, daha küçük bir satır (`supportingText`, yazısı `supportingTextStyle`) alır. Grupların arasına bir `PantrixDivider` konur.
- **Silen ve seçilemeyen satır.** `destructive: true` etiketi ve simgeyi menünün silme renginde çizer: başka bir renk verilmezse temanın `danger` rengi. `.disabled(true)` satırı soluk çizer: basılmaz ve ok tuşları onu atlar.
- **Yön ve hiza.** `side` panelin çapanın hangi yanında açılacağını, `alignment` o yan boyunca nasıl hizalanacağını söyler: söylenmezse altta, çapanın başından sarkar. İstenen yanda yer yoksa karşı yana geçer.
- **Pencerenin içinde.** Panel pencerenin kenarlarına, çubuklarına ve klavyeye stilin `margin`'inden fazla yaklaşmaz: kenardaki bir çapada içeri kayar.
- **Genişlik ve yükseklik.** Panel en uzun satırı kadar geniştir, stilin en dar ve en geniş genişliği arasında; daha uzun bir etiket tek satırda kesilir. En çok yüksekliğe sığmayan satırlar panelin içinde kayar. Bir satır bir parmağın istediği 44 puntodan kısa olmaz.
- **Klavye.** Bağlı bir klavyede oklar satırlar arasında gezer ve sondan başa döner, Home ve End ilk ve son satıra gider, Return ve boşluk satırı seçer, Escape menüyü kapatır. Menü açılırken hiçbir satır odağı göstermez: ilk aşağı ok ilk satıra gider. Menü açıkken altındaki sayfa odak göstermez.
- **İşaretçi.** Bir iPad'de işaretçinin üstünde durduğu satır hafifçe dolar.
- **Renkler ve stil.** `colors` (`PantrixMenuColors`) panelin ve satırların rengini, `style` (`PantrixMenuStyle`) köşeleri, genişlikleri, en çok yüksekliği ve satırın ölçülerini verir. Yalnızca verilen alanlar değişir, gerisi temanın kalır.
- **VoiceOver.** Simge okunmaz: VoiceOver'a satırın etiketi söylenir. Kısayol gösterilir ve okunur, ama bağlanmaz: tuşları bağlamak uygulamanın işidir. VoiceOver menü açıkken onun içinde kalır, çıkış hareketi menüyü kapatır.
- **Seçili satır.** Her biri tek bir şey seçen satırlar arasında, bir dil ya da bir sıra, geçerli olan `selected`'dır: sonunda etiketin renginde bir işaret durur ve VoiceOver'a seçili olduğu söylenir.
- **Başlık.** `title` satırların üstünde soluk bir satırdır, dar pencerede sheet'in başlığı. `titleTrailing` o satırın sonuna başlığın yazısında ve renginde bir parça koyar: bir sayı.
- **Dar pencerede sheet.** `presentation` varsayılan olarak `.adaptive`'dir: dar bir pencerede, dik tutulan bir iPhone'da, menü alttan bir sheet'tir, daha geniş pencerede çapanın yanında bir panel. Sheet'te satırlar sheet kadar geniştir, aşağı sürüklemek kapatır ve kısayollar yazılmaz. `.popover` ve `.sheet` her pencerede birini seçer. Menü açılırken seçilir, kapanana kadar değişmez.

## MenuRowActions: Satır eylemleri
En yalın hâli: bir dosyanın "daha fazla" düğmesi menüyü açar. Menünün açık olup olmadığı ekranın durumudur ve `visible` ona bağlıdır: true yapan düğme, false yapan menüdür. Silen satır bir `PantrixDivider`'ın altındadır ve `destructive` ile temanın `danger` rengindedir.

Bir satırı seç: önce menü kapanır, sonra satırın `action`'ı çalışır; kartın "Son olay" satırı en son olanı söyler. Dışına basmak ve Escape yalnızca kapatır. `onDismiss` kütüphanenin değil bu sayfanındır: kodun sonunda, bağın üstünde, menünün kapandığını söyleyen birkaç satır.

`tagKey` verilen menünün satırları otomasyon için onun içinde adlandırılır: buradaki "Sil" satırının etiketi `Menu_row_actions.MenuItem_delete`'tir ve başka bir menünün "Sil" satırıyla karışmaz.

## MenuIconsAndShortcuts: Simge ve kısayol
`icon` etiketin önünde bir simge çizer: etiketin renginde ve stilin simge boyutunda. Simge etiketin söylediğinin resmidir; VoiceOver yalnızca etiketi okur. `shortcut` aynı işi yapan tuşları satırın sonunda gösterir. Kısayol yalnızca gösterilir ve okunur: tuşları bağlamak uygulamanın işidir. `presentation: .popover` menüyü telefonda da panel tutar: bir sheet kısayolları yazmaz.

`.disabled(true)` satırı soluk çizer: "Klasöre taşı" basılmaz ve ok tuşları onu atlar. `destructive` etiketi de simgeyi de silme renginde çizer.

## MenuSelectedRow: Seçili satır
Her satırı tek bir şey seçen bir menü: listenin sırası. Geçerli olan `selected`'dır: sonunda etiketin renginde bir işaret durur, VoiceOver'a seçili olduğu söylenir. Başka bir sıra seç: işaret onun satırına geçer, düğme de yeni sırayı yazar.

## MenuSupportingText: İkinci satır
`supportingText` etiketin altına ikinci, daha küçük bir satır koyar: seçimin neye götürdüğü. Burada her dilin altında sitenin o dildeki adresi, kod yazısıyla (`supportingTextStyle`) ve etiketten daha sessiz bir renkte. Satır onu taşıyacak kadar uzar; VoiceOver ikinci satırı etiketten sonra okur. İkinci satır en çok iki satırdır, ötesi kesilir.

## MenuTitleAndTrailingText: Başlık ve satırın sonunda bir sayı
`title` menünün en üstünde, satırlardan önce, ne seçildiğini söyleyen soluk bir satırdır; dar bir pencerede menü bir sheet olduğunda sheet'in başlığıdır ve VoiceOver onu menü açılırken söyler. `trailingText` satırın sonunda kısa bir metindir: burada her biçimde kaç belgenin olduğu, kod yazısıyla (`trailingTextStyle`).

`titleTrailing` başlığın satırının sonuna uygulamanın kendi parçasını koyar, başlığın yazısında ve renginde: burada kaç biçim olduğu. Sheet'te de başlığın sonundadır ve VoiceOver onu başlıktan sonra okur.

## MenuSideAndAlignment: Yön ve hiza
`side` panelin çapanın hangi yanında açılacağını, `alignment` o yan boyunca nasıl hizalanacağını söyler. Söylenmezse menü altta, çapanın başından sarkar: `side: .bottom` ve `alignment: .start`. İki tür, `PantrixPopoverSide` ve `PantrixPopoverAlignment`, popover'ındır; menü onları paylaşır.

Baş ve Son yazı yönüne göre değişir: soldan sağa bir düzende Baş soldur. Panel çapanın yanındayken (Baş ya da Son) hiza dikeydir: Baş üst kenarları, Son alt kenarları buluşturur.

İstenen yanda yer yoksa menü karşı yana geçer: Üst'ü seç ve düğme pencerenin üst kenarına yakınken aç. İki yanda da yer yoksa menü istenen yanda kalır ve pencerenin içine, çapanın üstüne kayar.

`presentation: .popover`: menü dar bir pencerede de bir paneldir, sheet değil; yönü ve hizası telefonda da görünür.

## MenuAtTheEdge: Kenarda
Pencerenin bitiş kenarına yakın bir "daha fazla" düğmesi. Menü çapasının başından sarkar; düğme kenara yakınken panel pencereden taşardı. Taşmaz: kenardan stilin `margin`'i kadar içeride kalacak şekilde kayar. Dar bir pencerede menü bir sheet olurdu; `presentation: .popover` onu her pencerede panel tutar.

Ölçü kart değil, penceredir. Kartın yanında panele yer kalacak kadar geniş bir pencerede, bir iPad'inki gibi, panel kaymaz ve düğmenin başından sarkar.

## MenuManyRows: Uzun liste
Otuz satır stilin en çok yüksekliğine (`PantrixMenuStyle`'ın `maxHeight`'ı) sığmaz: panel o yükseklikte kalır, satırlar içinde kayar. Klavyede End son satıra, Home ilk satıra gider; tuşların gittiği satır görünen yere gelir.

`presentation: .popover`: dar bir pencerede de panel. Bir sheet'te satırlar sheet'in içinde kayar, sheet en çok pencere kadar yüksektir.

## MenuWidths: Genişlik
Panel en uzun satırı kadar geniştir, stilin en dar ve en geniş genişliği arasında (`PantrixMenuStyle`'ın `minWidth` ve `maxWidth`'i). "Kısa" menüsünün etiketleri en dar genişlikten kısadır: panel o genişlikte kalır. "Uzun" menüsünün ilk etiketi en geniş panele sığmaz: tek satırda kesilir.

`presentation: .popover`: bir sheet pencere kadar geniştir; panelin genişliği dar bir pencerede de görünsün diye iki menü de paneldir.

## MenuOwnStyle: Kendi stili
`style` yalnızca bu menünün geometrisini değiştirir: `PantrixMenuStyle`'ın verilen alanları değişir, gerisi temanın stilinden gelir. Burada panelin köşeleri temanın büyük köşesidir (`shape: .large`), panel en az 240 punto genişliğindedir, satırları 56 punto yüksekliğinde ve simgeleri 28 puntodur.

Menüye verilen stil satırlarını da çizer; `PantrixMenuItem` ayrıca stil almaz. Verilen genişlik ve yükseklik temanın yoğunluğuyla ölçeklenir; köşeler ve simgenin boyutu ölçeklenmez.

`presentation: .popover`: bir sheet'in köşeleri ve genişliği sheet'indir, panelin stili orada yalnızca satırları çizer; stil dar bir pencerede de görünsün diye menü paneldir.

## MenuOwnColors: Kendi renkleri
`colors` menüye temanın değil, verilen renkleri verir: burada temanın hiçbir rolünde olmayan, uygulamanın kendi moru. `PantrixMenuColors`'ın yalnızca verilen alanları değişir, gerisi temanın kalır. Silen satır da (`destructive`) bu dolguda okunan bir renk alır: temanın `danger`'ı yalnızca temanın kendi zeminlerinde okunur.

Temanın ikinci ve soluk yazı renkleri yalnızca temanın kendi zeminleri içindir. Bu dolguda kısayol satırın renginde, seçilemeyen satır o rengin bir payında çizilir. Grupların arasındaki çizgiye renk verilmez: dolgunun üstünde o da satırın renginin bir payıdır. `presentation: .popover` kısayolu ve panelin kenarını telefonda da gösterir: bir sheet'te ikisi de yoktur.

Rolü olmayan bir dolguda `content` de verilir: o dolgunun üstünde neyin okunduğunu tema bilmez. Dolgu temanın bir rolünün rengiyse, `theme.colors.primary.container` gibi, satırlar kendiliğinden o rolün eş rengini alır.

## MenuInTheOtherTheme: Başka temadaki bir bölümde
Sayfanın tersi renkte bir bölüm ve içinden açılan bir menü. Bölüm ikinci bir temadır (`PantrixTheme(darkTheme:)`): açık sayfada koyu, koyu sayfada açık. Menü o temanın içinde çağrıldığı için onun renklerindedir: bütün pencerenin üstünde, kendi katmanında çizilse de çağrıldığı yerin temasını taşır.

## MenuInADialog: Dialog içinde
Bir dialog'un içinden açılan menü. Menü dialog'un üstünde, kendi katmanındadır: Escape önce menüyü kapatır, dialog'u bir sonraki kapatır. Menünün dışına, dialog'un içine basmak da yalnızca menüyü kapatır.

## MenuAdaptive: Dar pencerede sheet
Aynı menü pencerenin genişliğine göre: karttaki pencere seçicisinden "Dar"ı seç, menü alttan bir sheet olarak açılır; "Geniş"te düğmenin yanında bir paneldir. Sheet'te satırlar sheet kadar geniştir, aşağı sürüklemek ya da scrim'e basmak kapatır, "Sil" kırmızı kalır. Kısayollar, parmak için olan sheet'te yazılmaz.

Menü açılırken seçilir: açıkken pencere değişse de sheet sheet, panel panel kalır; sonraki açılış yeni pencereye göredir. Varsayılan budur; `presentation: .adaptive` yalnızca görünsün diye yazılı.

## MenuStaysOpen: Menüde kalan bir satır
Menüyü kapatmayan bir satır (`PantrixMenuItem(closes: false)`): "Rolü değiştir" menünün yerinde rolleri açar, bir geri satırıyla. Rol seçilince menü kapanır.
