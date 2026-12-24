Kullanıcının o an yaptığı işle ilgili bir mesaj, ilgili olduğu şeyin yanında: az önce gönderilen form, silinmek üzere olan satır, bir kez daha bakılması gereken alan.

Alert içeriğin içinde durur, bulunduğu yerin genişliğindedir ve ekran onu kaldırana kadar kalır. Uygulamanın az önce yaptığı bir şeyi birkaç saniyeliğine, bütün ekranın üstünde söyleyen ise snackbar'dır.

- **Altı ton.** `tone` alert'in rengini, ikonunu ve nasıl duyurulduğunu seçer. Anlamlı dört ton, `.info`, `.success`, `.warning` ve `.danger`, işin nasıl gittiğini yalnızca renkle söylemez: renk tek başına onu göremeyene ulaşmaz. `.primary` ve `.neutral` bunu söylemez ve kendi ikonları yoktur.
- **Üç çizim.** `variant`: `.soft` tonun soluk dolgusu, `.outline` dolgusuz bir kenar, `.accent` dolguyla birlikte baş kenarda bir çubuk: soldan sağa düzende solda, sağdan sola düzende sağda.
- **Bağlantılı mesaj.** Mesaj bir `AttributedString` de olabilir: içindeki bağlantı alert'in yazı renginde ve altı çizilidir.
- **Başlık ve ikon.** `title` mesajın üstünde, daha kalın bir satırdır. `icon` tonun kendi ikonunun yerine başka bir ikon koyar, `showIcon: false` ikonu kaldırır.
- **Eylem.** `action` mesajın altına, bitiş kenarına bir ya da iki küçük düğme koyar. `actionPlacement: .end` onları metnin yanına, alert'in sonuna alır: geniş bir pencerede alert metni kadar yüksek kalır.
- **Kapatma.** `onDismiss` verilince bir kapatma düğmesi çıkar. Alert kendiliğinden kaybolmaz: çağıran onu göstermeyi bırakana kadar durur.
- **Ekran okuyucu.** VoiceOver başlığı ve mesajı alert belirdiğinde birlikte söyler, mesaj değişince yeniden: `.danger`'ı acil bir şey olarak. `announce: false` bunu kapatır. Elle okunurken eylem ve kapatma düğmesi metinden sonra gelir.
- **İlk satır.** İkon ve kapatma düğmesi, yazı ne kadar büyütülürse büyütülsün, metnin ilk satırında durur. İkonlu ve ikonsuz alert aynı yüksekliktedir.
- **Ölçüler.** Köşeler temanın `.medium`'u, iç boşluk 12 punto, çubuk 4 punto genişliğindedir (`PantrixAlertStyle`).
- **Yazı.** `textStyle` mesajın yazısını, başlık onun kalınıyla, değiştirir; ikon ve kapatma düğmesi o yazının ilk satırında durur.
- **Kendi renkleri.** `PantrixAlertColors` dolguyu, yazının ve tonu işaretleyenlerin rengini, `border` ikondan ayrı bir kenarın rengini verir; ikonu ve duyurulma biçimini yine ton belirler.
- **Otomasyon.** `tagKey` ile alert `Alert_<tagKey>`, kapatma düğmesi `AlertClose_<tagKey>` olur. Bir kapatma, tonu ve çizimiyle bildirilir; mesajıyla hiçbir zaman.

## AlertPlain: Mesaj ve başlık
En az yazılan hâli yalnızca mesajdır: ton `.info`, çizim `.soft` olur, ikon tondan gelir. Alert bulunduğu yerin genişliğini doldurur.

`title` mesajın üstüne daha kalın yazılan bir satır koyar: alert'in neyle ilgili olduğunu birkaç sözcükle söyler. VoiceOver başlığı ve mesajı birlikte duyurur.

## AlertTones: Altı ton
`tone` temanın bir renk rolüdür; alert'in rengini, ikonunu ve VoiceOver'ın onu nasıl duyurduğunu birlikte seçer. `.danger` acil olarak duyurulan tek tondur: ardından söylenen hiçbir şey onu yarıda kesmez.

`.primary` ve `.neutral` işin nasıl gittiğini söylemez; ikonları yoktur. Onlardaki alert, çevresindeki metinden ayrılmış bir nottur: denenecek bir özellik, gözü çağırmayan bir bilgi.

## AlertVariants: Üç çizim
`variant` alert'in nasıl çizildiğini seçer: soluk dolgu, yalnızca kenar ya da dolguyla birlikte baş kenarda bir çubuk. `.soft` varsayılandır ve bir sayfanın üstünde istenen odur. `.accent` alt alta duran uyarıları bir bakışta ayırır.

`.outline` bir kart ya da bir dialog içindir: soluk bir dolgu onların kendi dolgusunda kaybolurdu. Buradaki, dolgulu bir kartın içinde: kendi dolgusu olmadığı için kartın dolgusu görünür ve yazısı kartın üstünde okunan renkle yazılır. Bu alert'in `announce`'u da false: kullanıcı gelmeden önce orada duran bir not, belirdiğinde duyurulmaz.

## AlertIcons: İkonu değiştirmek ve kaldırmak
`icon` yazının önündeki işarettir: verilmezse tonun kendi ikonu. `showIcon: false` onu kaldırır. `.primary` ve `.neutral` tonun kendi ikonu yoktur; burada ikisine birer ikon verildi. İkon hiçbir zaman okunmaz: neyi anlattığını mesaj söyler.

İkonlu ve ikonsuz alert aynı yüksekliktedir: metnin ilk satırı, yanında ikon olsun olmasın bir ikon kadar yer tutar.

## AlertActionAndDismiss: Eylem ve kapatma
İki eylemi ve kapatma düğmesi olan uyarı. `action` düğmeleri mesajın altına, bitiş kenarına koyar. Metin düğmesinin kendi rengi markanınkidir; tonun rolünden alınan `buttonColors(.text)` onu tonun renginde çizer ve tonun dolgusunda o okunur.

`onDismiss` verildiği için bir kapatma düğmesi var. Çarpıya ya da "Sonra"ya bas: alert'i kaldıran alert değil, ekranın durumudur; yerine onu geri getiren düğme gelir.

## AlertActionAtTheEnd: Eylem sonda
`actionPlacement: .end` eylemi mesajın altına değil, alert'in sonuna, metnin yanına koyar; düğme alert'in yüksekliğinin ortasında, kapatma düğmesinden önce durur. Metin, düğmenin bıraktığı yerde satır atlar. Bir iki satırlık bir alert geniş bir pencerede böylece metni kadar yüksek kalır; dar bir pencerede eylem altta daha iyi durur, bu yüzden yerini ekran pencereye göre seçer.

## AlertFormError: Form hatası
Gönderilince hata veren bir form. "Gönder"e bas: hata alert'i o anda düğmenin üstünde belirir. Tonu `.danger` olduğu için VoiceOver onu hemen, o an söylediğini keserek ve sonuna kadar söyler. Çarpı onu kaldırır.

## AlertWithALink: Bağlantılı mesaj
Mesaj bir `AttributedString` de olabilir: bir sözcüğü kalın yazmak ya da bir bağlantı koymak için. Bağlantı, metnin `link` verilen bir parçasıdır; alert onu yazısının renginde ve altı çizili çizer.

Basınca ne olacağını SwiftUI'ın `openURL`'ü söyler: bağlantının adresi açılır, ekran ona buradaki gibi kendisi yanıt vermedikçe.

## AlertOwnColors: Kendi renkleriyle
Dolgusu, yazısı ve işaretlerinin rengi dışarıdan verilen bir alert: `PantrixAlertColors` içinde dolgu (`container`), yazı (`content`) ve tonu işaretleyenler (`accent`), yani ikon, `.outline`'ın kenarı ve `.accent`'in çubuğu. Verilmeyen renk tonunki kalır. İkonu ve duyurulma biçimi yine tonundan gelir: değişen yalnızca neyle boyandığıdır.

## AlertOwnStyle: Kendi stiliyle
`style` alert'in geometrisini değiştirir: köşeleri, iç boşluğu, parçalarının arasını, `.outline`'ın kenarının ve `.accent`'in çubuğunun kalınlığını. Yalnızca verilen alanlar değişir, gerisi temanın stilinden gelir.

Üçüncüsü bir not: dolgusu ve ikonu tonun, kenarı onlardan ayrı bir renkte (`PantrixAlertColors(border:)`), iç boşluğu yatayda ve dikeyde ayrı (`horizontalPadding`, `verticalPadding`), yazısı temanın `label`'ı (`textStyle`): ikon ve kapatma düğmesi o yazının ilk satırında durur, rengi yine alert'indir.

Dördüncüsü küçük bir yazının alert'i: `iconSize` ikonu ve metnin ilk satırını ikon ölçeğinin bir adımına indirir, böylece ikon küçük yazının yanında büyük durmaz.
