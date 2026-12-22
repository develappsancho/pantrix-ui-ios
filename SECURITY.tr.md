# Güvenlik Politikası

English: [SECURITY.md](./SECURITY.md)

## Desteklenen sürümler

Pantrix UI iOS'un henüz bir sürümü yok. İlk sürüme, 1.0.0'a kadar güvenlik düzeltmelerini ana dal, ondan sonra son sürüm
alır.

## Bir açığı bildirmek

Bir açığı bir issue'da, bir pull request'te ya da bir tartışmada bildirmeyin: onları herkes okur. GitHub'ın özel açık
bildirimiyle bildirin: deponun **Security** sekmesi, sonra **Report a vulnerability**. O henüz açık değilse proje sahibine,
[@developersancho](https://github.com/developersancho)'ya yazın ve yalnızca bildirecek bir şeyiniz olduğunu söyleyin.

Bir bildirim şunları söyler:

- sürümü ya da commit'i, görüldüğü iOS sürümlerini ve cihazları;
- bir saldırganın ne yapabildiğini ve bunun neye bağlı olduğunu;
- açığı gösteren adımları, varsa bir kavram kanıtıyla.

## Sonrasında

- **5 iş günü içinde:** bildirimin ulaştığına dair bir cevap.
- **30 gün içinde:** bir değerlendirme ve bir plan: bir açık olup olmadığı, ne kadar ciddi olduğu, düzeltmenin ne zaman
  gelebileceği.
- **Düzeltme:** bir sürümle gelir. Açık o zaman değişiklik günlüğünün `Security` bölümünde ve bir GitHub güvenlik
  bildiriminde anlatılır.
- **Teşekkür:** bildiren, isterse, bulduğu şeyle anılır.

Lütfen düzeltme çıkana kadar açığı kendinize saklayın.

## Kapsamdakiler

Kütüphanenin kendi kodu, en çok da söz verdikleri:

- **Analitik olaylar metin taşımaz.** Bir etkileşim içeriğiyle değil kimliğiyle anlatılır: bir kişinin yazdığı ya da
  okuduğu metin hiçbir olaya girmez. Onu oraya koyan bir bileşen bir hata değil, bir açıktır.
- **Dosyalar.** Dosya API'sinin sistemin seçicilerinden ve bırakılanlardan okudukları.
- **Pano.** Pano API'sinin neyi, ne zaman kopyaladığı.
- **Uygulamanın denetlemediği girdi.** Böyle bir girdiyi okuyan bir bileşen onunla çökmemeli, takılmamalıdır.
- **Yayımlananlar.** Bu deponun sürüm etiketlerindeki paket, ve bir etiketin hiç yerinden oynamaması.

## Kapsam dışındakiler

- **Demo,** gösterdiği kütüphaneden gelmiyorsa.
- **`Tools/`'taki araçlar:** onları hiçbir uygulama almaz.
- **Apple'ın çatılarından birindeki açık.** Apple'a bildirin. Pantrix UI iOS onu açığa çıkarıyorsa burada kapsamdadır.
