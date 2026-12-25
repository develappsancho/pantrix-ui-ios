## PantrixIconSizes

> The icon size scale: the sizes icons are drawn at, the ones a screen draws itself and the components' own.
İkon boyutu ölçeği: ikonların çizildiği boyutlar, bir ekranın kendi çizdiklerinin de bileşenlerinkilerin de.

> The density does not scale it: an icon is part of what a control says, as its label's type is, and somebody who asked for a tighter layout has not asked for smaller icons.
Yoğunluk onu ölçeklemez: ikon, etiketinin yazısı gibi, bir kontrolün söylediğinin parçasıdır; daha sıkı bir düzen isteyen daha küçük ikon istememiştir.

> Makes a scale of its steps, from `xs` through `sm`, `md` and `lg` to `xl`: Pantrix's own but for the ones that are given.
Adımlarıyla bir ölçek kurar, `xs`'ten başlayıp `sm`, `md` ve `lg` üzerinden `xl`'ye: verilenler dışında Pantrix'in kendisininkiler.

### xs

> 12 points by default: an icon beside a caption, in a tag or a badge.
Varsayılanı 12 punto: bir altyazının yanındaki, bir etiketteki ya da bir rozetteki ikon.

### sm

> 14 points by default: an icon beside small text, in a small control.
Varsayılanı 14 punto: küçük bir yazının yanındaki, küçük bir kontroldeki ikon.

### md

> 16 points by default: an icon beside body text, in a field, a menu or a list.
Varsayılanı 16 punto: gövde yazısının yanındaki, bir alandaki, bir menüdeki ya da bir listedeki ikon.

### lg

> 20 points by default: an icon in a control of the system's size, a tab or a navigation item.
Varsayılanı 20 punto: sistemin boyutundaki bir kontroldeki, bir sekmedeki ya da bir gezinme öğesindeki ikon.

### xl

> 24 points by default, the largest step: an icon that stands on its own, in a large control.
Varsayılanı 24 punto, en büyük adım: tek başına duran, büyük bir kontroldeki ikon.

## PantrixIconSizeSpec

> The size a component's style asks for an icon at: a step of the theme's icon size scale, `.medium`, or a size of its own, `.fixed(40)`.
Bir bileşenin stilinin bir ikonu istediği boyut: temanın ikon boyutu ölçeğinin bir adımı, `.medium`, ya da kendi boyutu, `.fixed(40)`.

### role

> A step of the theme's scale.
Temanın ölçeğinin bir adımı.

### fixed

> A size that is the same in every theme.
Her temada aynı olan bir boyut.

### extraSmall

> The scale's smallest step.
Ölçeğin en küçük adımı.

### small

> The scale's second step.
Ölçeğin ikinci adımı.

### medium

> The scale's middle step.
Ölçeğin orta adımı.

### large

> The scale's fourth step.
Ölçeğin dördüncü adımı.

### extraLarge

> The scale's largest step.
Ölçeğin en büyük adımı.

### resolve

> The size itself.
Boyutun kendisi.

### resolve sizes

> The scale a step is read from.
Bir adımın okunduğu ölçek.

## PantrixIconSizeRole

> A step of the theme's icon size scale.
Temanın ikon boyutu ölçeğinin bir adımı.

> A component's style names the step rather than a size, so one style serves every theme: an app that draws its icons larger gives the theme a larger scale, and every component's icons follow it.
Bir bileşenin stili bir boyut değil, adımı söyler; böylece tek bir stil her temaya yeter: ikonlarını daha büyük çizen bir uygulama temaya daha büyük bir ölçek verir ve her bileşenin ikonları onu izler.

### extraSmall

> The scale's smallest step, `xs`.
Ölçeğin en küçük adımı, `xs`.

### small

> The scale's `sm`.
Ölçeğin `sm`'si.

### medium

> The scale's `md`.
Ölçeğin `md`'si.

### large

> The scale's `lg`.
Ölçeğin `lg`'si.

### extraLarge

> The scale's largest step, `xl`.
Ölçeğin en büyük adımı, `xl`.

## PantrixThemeValues.iconSize

> The icon size a style asks for, on the theme's scale.
Bir stilin istediği ikon boyutu, temanın ölçeğinde.

### spec

> What the style asks for.
Stilin istediği.
