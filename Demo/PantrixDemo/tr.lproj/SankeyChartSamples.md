Neyin nereden nereye, ne kadar aktığını gösteren grafik. Düğümler kolonlarda durur; aralarında, akan miktar kadar geniş bantlar uzanır: bir sitenin ziyaretçilerinin nereden gelip neye devam ettiği, bir bütçenin neyden oluşup neye harcandığı.

- **Düğümler ve bağlantılar.** Grafik düğümlerini (`PantrixSankeyNode`) ve aralarındaki bağlantıları (`PantrixSankeyLink`) alır; bir bağlantı iki düğümünü anahtarlarıyla söyler. Aynı iki düğüm arasındaki bağlantılar tek bir akıştır.
- **Kolonlar.** Kolonlar bağlantılardan çıkar: içine hiçbir şey akmayan düğüm ilk kolonda, ötekiler kendisine akanların sonuncusundan bir kolon ileride, dışına hiçbir şey akmayan düğüm son kolonda durur. `align` birden çok kolonda durabilecek düğümün yerini seçer: `.justify`, `.start`, `.end`, `.center`. Bir kolonun düğümleri, akışları olabildiğince kesişmeyecek sıraya dizilir; `order: .given` verildikleri sırada bırakır.
- **Ölçü.** Bir düğüm, içine akanla dışına akanın büyüğü kadar yüksektir; bir bant, akan miktar kadar geniştir. Düğümün genişliği ve bir kolonun iki düğümü arası `PantrixChartStyle`'ın `nodeWidth`'i ve `nodeGap`'idir.
- **Değerler ve paylar.** `labels: PantrixChartDataLabels()` her düğümün saydığı miktarı adından sonra yazar; `format`'ı onu bir paya da çevirebilir. İkisine birden yer yoksa ad kısalır, değer durur.
- **Akışın rengi.** Bir akış çıktığı düğümün rengindedir; `PantrixSankeyLink`'in `color`'ı onu ötekilerden ayırır, bandını da tooltip'teki satırını da.
- **Gösterilen düğüm.** Dokunulan ya da bir iPad'in imlecinin üstünde durduğu düğüm bir halkayla işaretlenir, akışları belirginleşir, ötekiler soluklaşır. Tooltip düğümü ve her akışını, öbür ucundaki düğümün adıyla yazar; düğüme ikinci dokunuş onu bırakır. Klavye bağlıyken oklar gösterdikleri yöndeki en yakın düğüme gider.
- **Gösterilen akış.** İmleç ya da parmak bir akışın üstündeyse akış belirginleşir, ötekiler soluklaşır ve tooltip iki düğümünü akış yönünde yazar ("Arama → Üye oldu"). Klavye düğümlerde kalır.
- **Reddedilenler.** Bir düğümden kendisine giden bağlantı, başladığı yere geri dönen bağlantılar ve grafikte olmayan bir düğümü söyleyen bağlantı reddedilir.
- **VoiceOver.** Önce grafiğin `accessibilityLabel`'ı, sonra kolon kolon her düğüm: saydığı miktar ve her akışı, nereden geldiği ya da nereye gittiğiyle.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen yer ve tooltip olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** Grafik `Sankey_<tagKey>`, bir düğüm `Sankey_<tagKey>.Node_<numara>` olarak etiketlenir. Bir düğüme basış, düğümün anahtarıyla, bir akışa basış iki düğümünün anahtarıyla (`kaynak>hedef`) bir `select` olayı olarak bildirilir.

## SankeyChartPlain: Ziyaretçiler nereden gelip nereye gidiyor
Üç kolon: ziyaretçilerin geldiği kaynaklar, sitede yaptıkları ve vardıkları son. Kolonları grafik bağlantılardan kendi çıkarır; bir kolonun düğümlerini de akışları kesişmesin diye kendi sıralar.

Bir düğüme dokun ya da iPad'in imlecini üstüne getir: düğümün akışları belirginleşir ve tooltip her birini öbür ucundaki düğümle birlikte yazar. Bir akışın üstünde yalnızca o akış belirginleşir ve tooltip onu iki düğümüyle yazar.

## SankeyChartBudget: Gelir ve harcama
İki kolon: bir ayın gelirleri ve harcandıkları yerler. Tooltip'in değerleri kısa yazılıyor (`PantrixChartTooltip`'in `format`'ı). Anahtarı çevir: düğümlerin adları kalkar (`names: false`) ve adlar yalnızca tooltip'te ve VoiceOver'da durur.

## SankeyChartShares: Paylar ve ayrılanların akışı
Her düğümün payı adından sonra yazılıyor (`labels`): `format` düğümün saydığını haftanın bin ziyaretçisine bölüyor. Sığmayan bir ad kısalır, pay durur. Ayrılanlara giden akış, çıktığı düğümün değil kendi renginde, gri (`PantrixSankeyLink`'in `color`'ı); dokun: tooltip'teki satırı da o renkte.

## SankeyChartPress: Bir düğüme basmak
Bir basış, düğümü alır: anahtarı `series`'inde, adı `name`'inde, saydığı miktar `value`'sundadır. Bir akışa basış akışı alır: çıktığı düğümün anahtarı `series`'inde, vardığı düğümünkü `x`'inde. Bir düğüme ya da iki kolon arasında bir akışa bas: kartın "Son olay" satırı basılanı yazar.

## SankeyChartAlign: Kolonların hizası ve sıra
Kolonların hizası (`align`). Reklamdan gelenler doğrudan ödemeye, aramadan gelenlerin bir kısmı hemen çıkışa akar: bu iki düğüm birden çok kolonda durabilir. "Yasla" dışına bir şey akmayanı son kolona, "Başa" olabildiğince öne, "Sona" içine bir şey akmayanı olabildiğince geriye, "Ortala" içine bir şey akmayanı aktığı ilk düğümün bir önüne koyar. Anahtarı çevir: düğümler kolonda verildikleri sırada durur (`order: .given`).

## SankeyChartOwnSizes: Kendi ölçülerin
Düğümlerin kendi ölçüleri: daha geniş düğümler (`nodeWidth`) ve bir kolonun düğümleri arasında daha çok boşluk (`nodeGap`). Verilmeyen alan temanınki kalır.

## SankeyChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada düğümler, akışlar ve adlar durur; gösterilen akış ya da düğüm dosyada öne çıkmaz.
