# LineageOS on the Samsung Galaxy Tab 3 Lite 7.0 (SM-T110)

**🇫🇷 Français** · [🇬🇧 English](#english)

Guide complet et testé pour installer **LineageOS 14.1 (Android 7.1.2)** sur la Samsung Galaxy Tab 3 Lite 7.0 Wi-Fi (**SM-T110**, `goyawifi`). Il décrit aussi le passage à **LineageOS 24.0 bêta 4 (Android 17)**.

Ce dépôt documente ce qui a réellement été fait, y compris les problèmes et leurs solutions. Le principal : une **boucle de démarrage vers TWRP**, causée par le drapeau `samsung_bootmode_setting.inf` de la partition PARAM, corrigée en changeant **un seul octet**.

| Document | Format |
|---|---|
| Guide en français | [Markdown](docs/guide-fr.md) · [PDF](pdf/Guide-LineageOS-14.1-SM-T110-FR.pdf) |
| English guide | [Markdown](docs/guide-en.md) · [PDF](pdf/Guide-LineageOS-14.1-SM-T110-EN.pdf) |

**Contenu du dépôt :**

| Dossier | Contenu |
|---|---|
| `docs/` | les guides, en français et en anglais |
| `pdf/` | les mêmes guides en PDF |
| `scripts/` | `find-bootmode-flag.ps1`, `clear-bootmode-flag.sh` et `compare-dumps.ps1`, pour diagnostiquer et corriger la boucle vers la recovery (voir §11.1 du guide) |
| `tools/build-pdf.py` | régénère les PDF à partir des fichiers Markdown (markdown-it-py et Microsoft Edge) |

> ⚠️ ROMs non officielles et expérimentales, **à vos risques**. Uniquement pour la **SM-T110**. Lisez l'avertissement au début du guide.

---

<a id="english"></a>

**🇬🇧 English** · [🇫🇷 Français](#lineageos-on-the-samsung-galaxy-tab-3-lite-70-sm-t110)

A complete, tested guide to installing **LineageOS 14.1 (Android 7.1.2)** on the Samsung Galaxy Tab 3 Lite 7.0 Wi-Fi (**SM-T110**, `goyawifi`). It also covers the move to **LineageOS 24.0 beta 4 (Android 17)**.

This repository documents what was actually done, including the problems and their fixes. The main one: a **boot loop into TWRP**, caused by the `samsung_bootmode_setting.inf` flag in the PARAM partition, fixed by changing **a single byte**.

| Document | Format |
|---|---|
| English guide | [Markdown](docs/guide-en.md) · [PDF](pdf/Guide-LineageOS-14.1-SM-T110-EN.pdf) |
| Guide en français | [Markdown](docs/guide-fr.md) · [PDF](pdf/Guide-LineageOS-14.1-SM-T110-FR.pdf) |

**What's in the repository:**

| Folder | Contents |
|---|---|
| `docs/` | the guides, in French and English |
| `pdf/` | the same guides as PDF |
| `scripts/` | `find-bootmode-flag.ps1`, `clear-bootmode-flag.sh` and `compare-dumps.ps1`, to diagnose and fix the recovery boot loop (see §11.1 of the guide) |
| `tools/build-pdf.py` | rebuilds the PDFs from the Markdown files (markdown-it-py and Microsoft Edge) |

> ⚠️ Unofficial, experimental ROMs, **at your own risk**. **SM-T110** only. Read the disclaimer at the top of the guide.

---

## Credits

- [jakaco/lineageos-14.1-goyawifi](https://github.com/jakaco/lineageos-14.1-goyawifi): LineageOS 14.1 for the SM-T110.
- [Issue #7](https://github.com/jakaco/lineageos-14.1-goyawifi/issues/7): PARAM boot-mode flag diagnosis (*ednahellen*, *dglabella*).
- [TWRP](https://twrp.me/samsung/samsunggalaxytab3lite70.html) by TeamWin.
- [1Jesper1/lt02-lineageos](https://github.com/1Jesper1/lt02-lineageos): LineageOS 24.0 (Jespert), with run4r.ses, samsung-goya and notnoelchannel.
- [LineageOS](https://lineageos.org).
- Written with the help of Claude (Anthropic's AI), from the operations actually carried out.

## Licence / License

Guides : [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) · Scripts : MIT. Voir / see [LICENSE.md](LICENSE.md).
