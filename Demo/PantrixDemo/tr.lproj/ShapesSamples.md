Şekil ölçeği: köşelerin ne kadar yuvarlak olduğu, kareden tam yuvarlağa. Bir bileşenin stili bir şekil değil, ölçeğin bir adımını söyler (`PantrixShapeRole`); adımın ne kadar yuvarlak olduğunu marka verir.

- **Adımlar.** `xs` 2, `sm` 4, `md` 8, `lg` 12, `xl` 16 punto; iki uç, `none` (kare) ve `full` (tam yuvarlak), her markada aynıdır. `theme.shapes` en yakın temanın ölçeğidir.
- **Hazır ölçekler.** `PantrixShapes.sharp` her adımı kareler, `PantrixShapes.pill` her adımı tam yuvarlak yapar. `PantrixShapes()` kütüphanenin kendi ölçeğidir.
- **Rol ve şekil.** `.role(_:)` ölçeğin bir adımıdır, `.large` onun kısasıdır; `.fixed(_:)` ölçeğe uymayan tek bir şekildir. İkisi de bir `PantrixShapeSpec`'tir ve `theme.shape(_:)` onu temanın ölçeğinde bir şekle çevirir.

## ShapesScale: Ölçek
Ölçeğin yedi şekli, temanın verdiği gibi: iki ucun arasında markanın beş adımı.

## ShapesPresets: Keskin ve hap
Aynı üç bileşen üç ölçekle: kütüphanenin kendisi (`PantrixShapes()`), `PantrixShapes.sharp` ve `PantrixShapes.pill`. Bileşenler bir şekil almadı: her biri stilinin söylediği adımı temanın ölçeğinden okur. Kart, metin alanı ve etiket bu yüzden markayla birlikte köşelerini değiştirir.

## ShapesRoleAndFixed: Bir rolün ve sabit bir şeklin
Uygulamanın kendi kutusu da ölçekten şekil alır. `PantrixShapeSpec.large` bir adımın adıdır: `theme.shape(_:)` en yakın temanın `lg`'sini verir ve marka değişince o da değişir. Ölçeğe uymayan bir şekil `.fixed(_:)` ile verilir: burada iki köşesi yuvarlak bir bilet, her markada aynı. İkisi de bir `PantrixShapeSpec`'tir: bir bileşenin stiline de böyle verilir.
