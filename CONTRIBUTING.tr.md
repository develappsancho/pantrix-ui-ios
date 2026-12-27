# Pantrix UI iOS'a Katkı

English: [CONTRIBUTING.md](./CONTRIBUTING.md)

Bu dosya, bir değişikliğin Pantrix UI iOS'a nasıl geldiğini, neyi taşıdığını ve nasıl denetlendiğini söyler. Kuralları
projenin kendisinindir; her değişiklik, kim yazarsa yazsın, onlara uyar.

## Başlamadan önce

- Bir hata ya da bir fikir bir issue'yla başlar: ne görüldüğü ya da istendiği, hangi iOS sürümlerinde ve cihazlarda,
  nasıl görüleceği.
- Daha büyük bir değişiklik koddan önce, issue'sunda bir kurgu önerisiyle başlar: yeni bir bileşen, yeni bir modül ya da
  genel API'de bir değişiklik. Öneri, değişikliğin ne için olduğunu, API'sinin bir taslağını ve yerini, tartılan
  seçenekleri ve açık soruları söyler. Kod, öneri üzerinde anlaşılınca gelir.
- Bir açık hiçbir zaman bir issue'da bildirilmez: [SECURITY.tr.md](./SECURITY.tr.md) nasıl bildirileceğini söyler.
- Katılan herkes [davranış kurallarına](./CODE_OF_CONDUCT.tr.md) uyar.

## Kurulum

- Xcode 27.3 ya da üstü, bir iPhone 18 Pro Max simülatörüyle. Kütüphane iOS 18 ve üstünde çalışır.
- `./pantrix help` deponun komutlarını sıralar. İlk komut araçları derler; bu bir iki dakika sürer.
- Testler simülatörde bir uygulamanın, `PantrixTestHost`'un içinde koşar: uygulama yoksa içinde bir şey bulunacak bir
  erişilebilirlik ağacı da yoktur. Bu yüzden pakette değil, `Demo/PantrixDemo.xcodeproj`'dadırlar.

## Kütüphanenin ölçüsü

- **Elle yazılır.** Pantrix UI'ın Compose Multiplatform kütüphanesi bunun ölçüsüdür: genel API'si, belgeleri, testleri,
  ekran görüntüleri, token'ları, sözcükleri ve etiketleri. Dosyaları hiçbir zaman bir araçla dönüştürülmez.
- **Hiçbir şeyi bir bağımlılık değildir.** Bu projenin ihtiyacı olanı bu proje yazar.
- **Karşılaştırılan burada durur.** O kütüphanenin deposu açık değildir; bu yüzden `Parity/`, izlenen commit'te ondan
  okunanı tutar: `api.json`, `tokens.json` ve `words.json`. Üçü elle değiştirilmez; onları `./pantrix parity follow`
  yazar.
- **Değişiklikleri bir aşamanın sonunda gelir.** İzlenen commit o zaman bilerek ilerletilir; değiştirdikleri o aşamanın
  işidir.

## API nasıl okunur

Bir parametre adını ve yerini korur. SwiftUI'ın her görünümde çalışan kendi yolu varsa o kullanılır. Bütün tablo
`Parity/mapping.txt`'dedir; [kurguda](./docs/SWIFTUI_LIBRARY.md) beş bileşen iki dilde yan yanadır.

- **Bir tip `Pantrix` öneklidir.** SwiftUI'ın da bir `ButtonStyle`'ı ve bir `ToolbarItem`'ı var.
- **Bir değer ve geri çağrısı tek bir bağdır:** `selected: $country`.
- **`tagKey` kapanışlardan önceki son parametredir.** Yeni bir parametre onun hemen önüne girer.
- **Bir yuva, varsayılanı `{ EmptyView() }` olan bir `@ViewBuilder` kapanışıdır.** Bir değer alan yuva, örneğin bir satırın
  ayrıntısı, onsuz ikinci bir `init` alır: Swift verilmeyen bir yuvanın tipini bilemez.
- **Metin bir `String`'dir.** Uygulama `String(localized:)` verir.

## Kütüphanenin kuralları

- **Yalnızca Apple'ın çatıları.** Başkasının paketi ve arayüz kütüphanesi yok; Swift Charts da yok, çünkü kütüphane
  grafiklerini kendisi çizer. UIKit yalnızca SwiftUI'da karşılığı olmayan yerde girer.
- **Metin Pantrix'in kendi sarmalayıcılarından geçer,** SwiftUI'ın `Text`, `TextField`, `SecureField` ya da
  `TextEditor`'ından değil.
- **`PantrixStrings` yalnızca sözcük tutar.** Bir ayar bir bileşenin parametresidir. Yeni bir alanın İngilizce, Türkçe ve
  Arapça sözcükleri vardır.
- **Otomasyon etiketleri `Component_key`'dir,** `tagKey`'den, test kapsamıyla nitelenir. Görünen metin hiçbir zaman bir
  etiketin kaynağı değildir.
- **Belgeler bir şeyin ne için olduğunu tam cümlelerle söyler,** nasıl çizildiğini değil, ve her parametreyi anlatır.
- **Ölçüler ve renkler token'lardan ve stillerden gelir.** Bir bileşenin ölçüleri `…Style.swift`'inde ya da kendi
  geometrisinin adlı bir sabitindedir; renkleri temadan ya da kendi renklerinden gelir.
- **iOS 18'den yeni bir API** `#available`'ın arkasında durur, eski sistemlerin onun yerine ne aldığıyla birlikte.
- **Özel hiçbir şey yok.** Apple'ın açmadığı bir şey `PantrixFoundation`'a ya da `PantrixComponents`'e girmez: bir uygulama
  bu yüzden geri çevrilir.

Lint bu kuralları, her birini adıyla, tutar (`./pantrix lint`). Bir bulgu düzeltilir ya da durduğu yerde, nedeniyle
bırakılır:

```swift
.multilineTextAlignment(.left) // lint:allow FixedSide: A JSON document is laid out from the left in every language.
```

Taban çizgisi yok: nedeni yazılmamış bir izin ve hiçbir şeye izin vermeyen bir izin de birer bulgudur.

## Uyumluluk

1.0.0'dan başlayarak kütüphane [Semantic Versioning](https://semver.org/lang/tr/)'e uyar ve 1.x içinde bir uygulamaya şunun
sözünü verir:

- **Kaynak.** Bir sürümle derlenen bir uygulama, sonraki her sürümle olduğu gibi derlenir. Bir çağrının dayandığı bir ad, bir
  parametre, bir tip ya da bir varsayılan yalnızca 2.0.0'da kalkar. Kalkacak olan önce, yerini alanla birlikte, kullanımdan
  kaldırılır.
- **Uygulamanın gözettiği iki şey.** Kütüphanenin bir `enum`'u küçük bir sürümde yeni bir değer alabilir; bu yüzden onun
  üzerindeki bir `switch`'in `default`'u olur. Uygulamanın kendi uzantısına verdiği ad `Pantrix` ya da `pantrix` ile başlamaz.
- **Otomasyon etiketleri** biçimlerini korur: bir uygulamanın testleri bileşenleri onlarla bulur.
- **Görünüş ve sözler** küçük bir sürümde inceltilebilir; değişiklik günlüğü bunu söyler.

Paket uygulamayla birlikte kaynaktan derlenir, bu yüzden sözü verilecek derlenmiş bir hâli yoktur. Kaynak sözünü `./pantrix
release prepare` tutar: `API/`'deki dökümleri son sürümünküyle karşılaştırır ve 1.x içinde bir çağrıyı bozan bir sürümü geri
çevirir. Bir adı ve aldıklarını görür; aynı adın altında değişen bir tip, dökümün kendi değişikliğinde görülür.

## Yeni bir bileşen

Aynı değişiklikte şunlarla gelir:

- belgeleri, ve yanındaki bir `…Previews.swift`'te açık ve koyu temada `#Preview`'ları;
- testleri: bir `HostedView`'da etiketinden bulunur, okunur, basılır; çizdiğine bir `Ink`'te bakılır. Bir hareketin ya da bir tuşun hesapladığı şey düz bir
  tipte hesaplanır ve orada sınanır, çünkü bir uygulamanın içindeki test bir dokunuş gönderemez. Yalnızca gerçek bir basışın
  gösterdiği şey `Demo/PantrixStage`'de bir sahne, dışarıda duran `UITests`'te bir test alır;
- `tagKey` alıyorsa adı, `UntaggedControl`'ın listelerinde (`Tools/`) ya da yalnızca okunanlar arasında;
- `Tests/Screenshots`'ta sahnesi, Compose Multiplatform kütüphanesindekinin adıyla ve sözcükleriyle, ve `Screenshots/`'ta açık
  ve koyu iki görüntüsü: `./pantrix screenshots --record`. Onlara bakılır: kayıt, ne gösterirse göstersin başarılı olur. O
  kütüphanenin bir kopyası bunun yanında duruyorsa görüntüler onun iOS görüntülerinin de üstüne konur;
- demo'da bir sayfa, Maestro akışıyla;
- `ai/keywords.txt`'teki satırı: bilindiği öteki adlar, İngilizce ve Türkçe.

Açık bir bildirimin belgesinin söylediği Türkçe de okunur, demonun API sekmesinde ve kodlama asistanları için yazılan
belgelerde: değişen bir yorumun Türkçesi de onunla değişir, `Demo/PantrixDemo/tr.lproj/api.<Page>.md`'de.
`swift test --package-path ai` eksik olanı söyler.

## Pull request açmadan önce

- **Her şey:** `./pantrix check`. Pull request'te neyin doğrulandığı, hangi cihazlarda, ve neyin doğrulanmadığı söylenir.
- **Genel API:** genel bir bildirim bilerek değiştiyse `./pantrix api --update`, yeniden yazılan `API/` aynı değişiklikte.
  Artık derlenmeyecek çağrıları adıyla söyler. İstenmemiş bir değişiklik bir bulgudur, güncellenecek bir döküm değil.
- **Eşitlik:** istenen bir fark `Parity/known-differences.txt`'de nedeniyle bir satır alır. Bütünüyle yazılan bir Kotlin
  paketi `Parity/complete.txt`'de satırını alır. Yazılacak olanları `build/parity.txt` sıralar.
- **Araçlar:** `Tools/`'ta bir şey değiştiyse `swift test --package-path Tools`.
- **Bir parmağın, imlecin, tuşun ya da VoiceOver'ın yaptığı:** bir değişiklik ona dokunuyorsa `./pantrix uitest`, imleç için
  bir iPad'de. `check`'in parçası değildir.
- **Bir simülatörde ya da cihazda:** görülen ya da dokunulan bir değişiklik elle denenir.

## Açık bir depo

Burada atılmış her commit'i herkes okuyabilir. Bir makinenin yolu, kişisel bir adres, bir imza takımı ve bir anahtar, tek bir
commit için bile olsa, hiçbir dosyaya girmez; `./pantrix check` onları arar. Paketi alan bir uygulama bütün geçmişi de
indirir; bu yüzden görüntüler yalnızca değişince yeniden kaydedilir.

## Açık maddeler

- Bir değişiklik sırasında göze çarpan ve onun dışında kalan şey, bir hata, bir risk, bir tutarsızlık, denetlenemeyen
  bir şey, [docs/OPEN_ITEMS.md](./docs/OPEN_ITEMS.md)'de başlığının altına girer: nerede olduğu, ne olduğu ve önerilen
  düzeltme. Pull request onu anar.
- Değişikliğin içindeki küçük bir şey onun yerine o değişiklikte düzeltilir.
- Kapanan bir madde işaretlenir ve neyle kapandığıyla tarihlenir; hiçbir zaman silinmez.
- Bu kütüphanenin ölçüsü olan Compose Multiplatform kütüphanesinde eksik ya da yanlış olan şey ise
  [docs/PANTRIX_FINDINGS.md](./docs/PANTRIX_FINDINGS.md)'ye girer.

## Değişiklik günlüğü

[CHANGELOG.md](./CHANGELOG.md) ve Türkçe kopyası [CHANGELOG.tr.md](./CHANGELOG.tr.md), kütüphaneyi kullanan biri için
neyin değiştiğini söyler.

- **Neyin satır aldığı:** kütüphanenin bir kullanıcısının görebileceği bir değişiklik, aynı commit'te `Unreleased`
  altında bir satır alır: yeni ya da değişen bir genel API, davranışta ya da görünüşte bir değişiklik, bir kullanıcının
  fark edeceği bir düzeltme. Yalnızca araçlar, testler, demo ve belgeler satır almaz.
- **Nereye:** satır türünün bölümüne gider: `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed` ya da `Security`.
- **Nasıl:** ilgili genel API'yi anar ve kullanıcı için neyin değiştiğini bir cümleyle söyler. Bir çağrıyı ya da bir
  davranışı kıran bir değişiklik **Kıran:** ile başlar.
- **İki dosya:** aynı satır Türkçe kopyaya, kendi bölümüne gider.

## Commit'ler

Bir commit mesajı tek satırdır, `[TYPE][Summary]`, başka hiçbir şey değil: gövde ve imza yok.

| Tür | Ne için |
| :--- | :--- |
| `DEV` | Yeni ya da değişen davranış: özellikler, API, yeniden düzenlemeler, araçlar, demo |
| `FIX` | Yanlış olup şimdi doğru olan davranış |
| `TEST` | Yalnızca testler ve koştukları kurulum |
| `DOCS` | Yalnızca belgeler |
| `CI` | Yalnızca CI hizmetinin koşturdukları |
| `RELEASE` | Bir sürümü hazırlamak ya da işaretlemek |

- Karışık bir commit ana amacının türünü alır; bir kerede teslim edilen iş tek mesajlı tek bir commit'tir.
- Özet İngilizcedir, emir kipindedir ve büyük harfle başlayan bir fiille başlar; bileşenleri ve API'leri genel adlarıyla
  anar; birkaç değişiklik, her biri kendi fiiliyle, virgüllerle ve sonuncusundan önce `and` ile sıralanır. Nokta almaz.

## Sürüm çıkarmak

Bir sürüm bu deponun bir etiketidir, `1.0.0`: Swift'in paket yöneticisi paketi onunla alır, yüklenecek bir şey yoktur. Onu proje
sahibi çıkarır; araçlardan hiçbiri commit, etiket ya da push yapmaz. [Rehberi](./docs/RELEASING.md) her adımı, bir sürümün
çıkmadan önce bir uygulamada nasıl denendiğini ve bir adım düşerse ne yapılacağını anlatır.

1. `./pantrix release prepare 1.1.0` numarayı değişiklik günlüklerine, README'lere, beceriye ve demo'ya yazar. Son sürümden sonra
   gelmeyen, ana sürümü içinde bir çağrıyı bozan ya da yama sürümünde bir şey ekleyen bir numarayı geri çevirir. Sürümü
   çıkaranın düzeltmelerle birlikte çıkmasını istediği ufak bir ekleme, `--with-additions` ile bir yamada gelir.
2. `./pantrix check` ve onun dışında kalanlar: `./pantrix uitest`, `./pantrix maestro` ve `./pantrix speed`. Sonra commit,
   `[RELEASE][Prepare 1.1.0]`, `main`'e gider.
3. `./pantrix release try 1.1.0 --revision <commit>` kendine ait hiçbir şeyi olmayan, paketi GitHub'dan alan bir uygulama kurar ve
   açar.
4. Commit etiketlenir, etiket gönderilir. Bir etiket sonra yerinden oynamaz: uygulamaların kilit dosyaları onu tutar.
5. `./pantrix release documents 1.1.0` kod asistanları için belgeleri etiketten tek bir dosyaya yazar; site onu okur:
   `pantrix-ui-ios-documents-1.1.0.zip`.
6. `./pantrix release notes 1.1.0` notları değişiklik günlüğünden yazar ve onları o dosyayla birlikte yayımlayan komutu verir.

## Diller

- **Kod, belgeleri ve commit mesajları** İngilizcedir.
- **Kökteki dosyalar** (bu dosya, README, değişiklik günlüğü, güvenlik politikası ve davranış kuralları) İngilizcedir,
  her birinin yanında bir Türkçe kopyası vardır (`*.tr.md`); ikisi birlikte değiştirilir.
- **`docs/guides`'taki rehberler** İngilizce ve Türkçedir, `x.md` ve `x.tr.md`; ikisinin biçimi aynıdır: aynı başlıklar,
  tablolar, listeler ve kod. `./pantrix docs` ikisini birbirine karşı, ikisindeki kütüphane adlarını da kütüphaneye karşı
  okur.
- **Kodlama asistanlarının okuduğu,** `ai/`'daki, İngilizcedir. Kaynaktan yazılanlar Türkçe de yazılır.
- **`docs/`'taki kurgu, açık maddeler ve sürüm rehberi** Türkçedir.

## Lisans

Pantrix UI iOS [Apache License 2.0](./LICENSE) ile lisanslanır. Bir katkı aynı lisansla yapılır: imzalanacak ayrı bir
sözleşme ve commit'lerde bir onay satırı yoktur.
