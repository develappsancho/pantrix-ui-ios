Bir verinin üstündeki kısa bir etiket: bir durum, bir kategori, bir sürüm. Etiket okunur: kaldırılan ya da seçilen şey bir çiptir, başka bir öğenin üstündeki sayı ya da nokta bir rozettir.

- **Altı ton.** `tone` etiketi temanın bir rolüyle çizer: `.primary`, `.info`, `.success`, `.warning`, `.danger` ve varsayılan `.neutral`. Marka rengi değişince bütün etiketler onunla değişir.
- **Üç biçim.** `.soft` rolün soluk dolgusudur ve varsayılandır; `.solid` rolün dolu rengidir, bir satırın asıl durumu için; `.outline` dolgusuzdur, kenarı ve yazısı rolün dolu rengindedir. Tema o rengi iki modunda da zeminlerinde okunacak biçimde seçer.
- **İkon ve nokta.** `icon` yazının önünde, yazının renginde durur. `dot` yazının önüne rolün dolu renginde küçük bir daire koyar: bir satırın içinde bulunduğu durum. İkon verildiyse nokta çizilmez.
- **Sözler, renk değil.** Anlamı yazı taşır: kırmızı bir "Gecikmiş", kırmızıyı göremeyen birine de aynı şeyi söyler. VoiceOver etiketi tek bir şey olarak, sözleriyle duyar; `accessibilityLabel` onların yerine geçer.
- **Basılmaz.** `action` verilmeyen etiket odak almaz, dokunma hedefi yoktur ve bir çipten alçaktır: bir satırın içinde satırı ele geçirmeden durur. `action` verilince bir düğmedir: kendisini değiştireni açan bir durum için.
- **Dört boyut.** `size` etiketin yüksekliğini, iç boşluğunu, ikonunu, noktasını ve yazısını seçer: `.medium` bir satırın ya da hücrenin etiketidir ve varsayılandır; `.extraSmall` ve `.small` bir adın, sayının ya da rolün yanında, `.large` bir panelin üstünde tek başına durur. Her boyutun ölçüleri ve yazısı `PantrixTagStyle`'dadır.
- **Yazı.** Sözler tek satırdır, boyutunun yazısıyla, `.medium`'da temanın `footnote`'uyla yazılır ve yer bittiği yerde "…" ile kesilir. `textStyle` verilirse onun üstüne gelir: verdiği alanlar boyutun yazısının yerine geçer. Yazı büyüyünce etiket de uzar; rengi her zaman etiketinkidir.
- **Dolgunun üstünde.** `.soft` ve `.solid` kendi zeminlerini getirir, her yerde rolün renkleriyle çizilir. Temanın zemini olmayan bir dolgunun üstünde `.outline`'ın kenarı ve yazısı orada yazılan renktedir.
- **Kendi renkleri.** `colors` tonun renklerinin yerine geçer: verilen kullanılır, verilmeyen tonun kalır. Bir rolün dolgusu verilince temanın onunla eşlediği renk de gelir.
- **Yükseklik ve şekil.** `.medium` bir etiket 22 punto yüksekliğindedir, bir çip 32; uçları yuvarlaktır, iOS'un kendi etiketleri gibi.

## TagTonesAndVariants: Tonlar ve biçimler
Her satırda bir biçim, her biçimde altı ton: `.soft`, `.solid` ve `.outline`. Her etiketin sözü, tonun ne anlattığını söyler; renk onu yalnızca destekler.

## TagIconsAndDots: İkon ve nokta
İkon yazının önünde, yazının renginde durur ve VoiceOver'a bir şey söylemez. Nokta rolün dolu rengindedir ve bir durumu söyler: çevrimiçi, kesinti, çevrimdışı. İkisi birden verildiğinde ikon çizilir.

## TagSizes: Boyutlar
Dört boyut: bir adın yanındaki büyük harfli durum `.extraSmall`, bir rol ya da sayı `.small`, bir satırın etiketi `.medium`, bir panelin üstünde tek başına duran `.large`. Her boyut kendi yüksekliğini, ikonunu, noktasını ve yazısını getirir: küçüklerde temanın `caption`'ı, `.medium`'da `footnote`'u, `.large`'da `label`'ı.

## TagInARow: Bir satırın durumu
Etiketin asıl yeri bir satırın sonu: faturanın durumu. Satır etiket kadar alçalmaz; etiket satırın içinde, satırı ele geçirmeden durur ve ona basılmaz. Satıra basmak bir şey yapacaksa onu satır yapar.

## TagTopics: Bir başlığın yanında
Bir yazının konuları, başlığının yanında: dolgusuz etiketler, renkli bir sayfada göze batmaz. Sığmayan etiketler alt satıra geçer; bunu `FlowRow` yapar, etiket değil. En alttaki etiketin yeri dardır ve sözü "…" ile kesilir.

## TagOnAFill: Bir dolgunun üstünde
Temanın zemini olmayan bir dolgunun üstünde, burada birincil rolün dolu renginde: `.soft` ve `.solid` kendi zeminlerini getirir, rolün renkleriyle çizilir. Dolgusuz `.outline` ise orada yazılan renkte, birincil rolün `onColor`'ındadır: kendi rolünün rengi o dolgunun üstünde okunmayabilir.

## TagOwnColors: Kendi renkleri ve kendi açıklaması
`colors`, temanın hiçbir rolünde olmayan bir renk verir: burada uygulamanın kendi moru. Verilmeyen renkler tonun kalır. Son etiketin `accessibilityLabel`'ı vardır: VoiceOver "Gecikmiş" yerine "Ödeme durumu: gecikmiş" der.

## TagWithAMenu: Menü açan bir durum
Basılan bir durum: `action` etiketi bir düğme yapar, `trailingIcon` sonuna bir ok koyar. Burada durumu değiştiren bir menüyü açar. Etiket küçük kalır; bir parmağa gereken 44 punto kadar, kenarlarının biraz dışından da basılır. Odakta bir halkası olur ve VoiceOver onu bir düğme olarak, durumu ile okur.

## TagOwnStyle: Kendi stiliyle
Kendi stiliyle: `PantrixTagStyle` etiketin köşesini, her boyutunun da yüksekliğini, iç boşluğunu, noktasını ve yazısını verir. Burada `.medium` etiketler 32 punto yüksekliğinde, 10 puntoluk noktalı ve temanın `label`'ıyla, kalın yazılır. Uçları `.full` ile tam yuvarlaktır; bu kütüphanenin de şeklidir, etiketleri köşeli olan bir tema için verilir. Verilmeyen her alan temanınkidir. Bir tema aynı stili `PantrixTheme(styles:)` ile bütün etiketlerine verir.

`borderDash` etiketin kenarını kesiklere böler: gerçeğinin yerine duran bir şeyi, bir simülatörü ya da bir taslağı işaretleyen etiket böyle ayrılır.

## TagMarkAndLive: Kendi işareti ve canlı nokta
Etiketin kendi işareti (`leading`): bir çalışma alanının baş harfleri küçük bir karonun üstünde. Canlı bir durumun noktası atar (`pulse`): noktadan büyüyüp solan bir halka. Sistem daha az hareket isterse nokta durur.
