# Ora artwork

The identity uses the two original Ora vector paths against paper or charcoal. The blue mark is the only accent. Desktop editions use a quiet monochrome impression. Marketing examples pair system type with Baskerville italic. The App Store artwork uses system type and native window captures from `app-store/screenshots/raw`.

| Placement | Files | Pixels |
|---|---|---|
| Mac desktops | [Dawn](../wallpapers/dawn.jpg), [Midnight](../wallpapers/midnight.jpg) | 5120 × 3200 |
| Website | [Caption preview](caption.jpg) | 2392 × 584 |
| GitHub | [Banner](github-banner.jpg), [Layouts](github-captions.jpg) | 2880 × 920, 2880 × 1800 |
| Product gallery | [Dark](hero-dark.jpg), [Light](hero-light.jpg), [Live](instant.jpg), [Compact](accurate.jpg), [Languages](languages.jpg), [Local](local.jpg), [Offline](offline.jpg), [Privacy](private.jpg), [Pricing](free.jpg), [Closing](say-it.jpg) | 2540 × 1520 |
| Social | [Square](square.jpg) | 2160 × 2160 |

Run from the repository root on macOS. The first two commands are only needed to change the original wallpaper artwork. The last rebuilds posters and localized store assets. Pass `--github` or `--store` to narrow the output.

```sh
swiftc -O design/ora/wallpaper.swift -o /tmp/ora-wallpaper
/tmp/ora-wallpaper
swift docs/posters/generate-posters.swift
```

The preview text is illustrative. The compact poster keeps its legacy URL to preserve links.
