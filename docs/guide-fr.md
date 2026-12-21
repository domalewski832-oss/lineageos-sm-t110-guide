# Installer LineageOS 14.1 (Android 7.1.2) sur la Samsung Galaxy Tab 3 Lite 7.0 (SM-T110)

*Guide pas à pas et retour d'expérience complet, problèmes et solutions compris.*

*Version du 21 décembre 2026.*

---

## Avertissement

- Ce guide décrit ce qui a été fait **sur une seule tablette SM-T110**. La ROM utilisée est **non officielle** et **expérimentale**.
- Installer une ROM personnalisée **efface les données** de la tablette. Cela peut aussi la rendre inutilisable si une étape est mal faite.
- Vous agissez **à vos risques et périls**. L'auteur de ce guide et les auteurs des logiciels cités ne sont pas responsables des dommages.
- **Ne flashez jamais** de bootloader ni de fichier PIT, et ne cochez **jamais** « Re-Partition » dans Odin.
- Ce guide est **uniquement pour la SM-T110** (Wi-Fi, nom de code `goyawifi`, ou `goya` pour TWRP). La SM-T111 (3G), la SM-T113, la SM-T116 et la Galaxy Tab 3 7.0 (SM-T210/T211) ne sont **pas** concernées.

---

## 1. Résumé

| | |
|---|---|
| Tablette | Samsung Galaxy Tab 3 Lite 7.0 Wi-Fi, **SM-T110** |
| Système d'origine | Android 4.2.2 (Jelly Bean) |
| Système installé | **LineageOS 14.1 r7** (Android 7.1.2), portage non officiel de *jakaco* |
| Recovery | **TWRP 3.6.2_9-0** officiel (nom de code `goya`) |
| Outils | Odin 3.07, pilote USB Samsung, ADB (platform-tools de Google) |
| Résultat | Tablette fonctionnelle : Wi-Fi, son, vidéo (YouTube) |
| Difficulté principale | Boucle de démarrage vers TWRP, causée par un drapeau dans la partition **PARAM** (voir §11.1) |

Les grandes étapes :

1. Installer **TWRP** avec **Odin**.
2. Démarrer dans TWRP **avec les boutons**.
3. Effacer **Dalvik / ART Cache**, **Cache** et **Data**.
4. Envoyer la ROM avec **`adb push`**, vérifier son empreinte, puis l'installer.
5. Redémarrer. Si la tablette revient sans cesse dans TWRP, remettre à zéro le drapeau de démarrage dans PARAM (§11.1).

---

## 2. La tablette

| Caractéristique | Valeur |
|---|---|
| Modèle | SM-T110 (Wi-Fi) |
| Nom de code | `goyawifi` (ROM), `goya` (TWRP) |
| Processeur | Marvell PXA986, 2 cœurs Cortex-A9 à 1,2 GHz |
| Puce graphique | Vivante GC1000 |
| Mémoire vive | 1 Go |
| Stockage | 8 Go (eMMC) + microSD jusqu'à 32 Go |
| Écran | 7 pouces, 1024 × 600 |

### Combinaisons de boutons

| Action | Boutons |
|---|---|
| **Mode Download** (pour Odin) | Tablette éteinte : **Volume bas + Home + Power**, puis **Volume haut** pour confirmer |
| **Recovery** (TWRP) | Tablette éteinte : **Volume haut + Home + Power**, relâcher au logo Samsung |
| **Forcer l'extinction** (même en mode Download) | **Power + Volume bas** pendant 10 à 15 secondes |

> **Règle d'or :** entrez dans la recovery **uniquement avec les boutons**. N'utilisez jamais un menu « Redémarrer en recovery » ni `adb reboot recovery`. Sur cette tablette, ces commandes peuvent bloquer le démarrage dans la recovery (voir §11.1).

---

## 3. Ce qu'il vous faut

### Matériel

- La tablette SM-T110, **chargée à plus de 60 %**. Une coupure de batterie pendant le premier démarrage est sans gravité, mais fait perdre du temps.
- Un câble USB **de données**, de préférence branché sur un port à l'arrière du PC, sans hub.
- Un PC sous Windows. Ce guide a été réalisé sous Windows 11.

### Logiciels et fichiers

| Élément | Source | Fichier | Taille | SHA-256 |
|---|---|---|---|---|
| Pilote USB Samsung | developer.samsung.com/android-usb-driver | Samsung USB Driver for Mobile Phones (1.7.61 utilisé) | — | — |
| Odin | non distribué officiellement par Samsung | Odin3 v3.07 (ou 3.13 / 3.14) | — | — |
| ADB | dl.google.com/android/repository/platform-tools-latest-windows.zip | platform-tools (signé par Google LLC) | 7,8 Mo | — |
| TWRP officiel | dl.twrp.me/goya | `twrp-3.6.2_9-0-goya.img.tar` | 10,9 Mo | `28fd2dcdd2d5be6eee20a3e2cf920b8244dce839cb0c5624d9feb4719694c0c1` |
| ROM | github.com/jakaco/lineageos-14.1-goyawifi (Releases) | `lineage-14.1-goyawifi-r7.zip` | 357,5 Mo (374 869 705 octets) | `1523a2870cf4e9e49cfd3daa1baa3a144b80954d292c764bfe149aabf36348e5` |

**Vérifiez chaque fichier** avant de vous en servir. Sous Windows PowerShell :

```powershell
Get-FileHash .\lineage-14.1-goyawifi-r7.zip -Algorithm SHA256
Get-FileHash .\twrp-3.6.2_9-0-goya.img.tar -Algorithm SHA256
```

**Remarques :**

- Le TWRP officiel de cette tablette porte le nom de code **`goya`**, et non `goyawifi`. L'installateur de la ROM l'accepte. Sur twrp.me, son statut est « Abandoned », mais les fichiers restent téléchargeables. Le fichier `.img.tar`, celui qu'utilise Odin, n'existe que jusqu'à la version 3.6.2. La 3.7.0 n'est proposée qu'en `.img`.
- Odin n'est pas distribué officiellement par Samsung. Si vous le téléchargez, analysez-le avec votre antivirus avant de le lancer.
- Avec le pilote Samsung 1.7.61, Windows reconnaît la tablette :
  - en mode Download, sur un port COM (`VID_04E8&PID_685D`) ;
  - dans TWRP, avec une interface ADB et MTP (`VID_04E8&PID_6860`).

---

## 4. Préparation

1. Vérifiez le modèle : **Paramètres > À propos de l'appareil**, ou l'étiquette au dos de la tablette. Il doit indiquer **SM-T110**.
2. **Copiez vos photos et fichiers** sur le PC.
3. Installez le **pilote USB Samsung**.
4. Décompressez **platform-tools** dans un dossier, par exemple `C:\tablette\platform-tools`.
5. Téléchargez TWRP et la ROM, puis **vérifiez leurs empreintes SHA-256** (§3).

---

## 5. Étape 1 : installer TWRP avec Odin

> Odin 3.07 exige les **droits administrateur**, c'est inscrit dans son manifeste. Windows empêche les autres programmes de cliquer dans une fenêtre lancée en administrateur. C'est donc **vous** qui faites les clics dans Odin.

1. Éteignez la tablette. Maintenez **Volume bas + Home + Power**, puis appuyez sur **Volume haut** pour confirmer. La tablette est en **mode Download**.
2. Branchez-la au PC et lancez Odin. Une case **ID:COM** doit s'allumer, par exemple `COM3`, et le journal doit afficher `Added!!`.
3. Réglez les **Options** :
   - ☐ **Auto Reboot** : **décochée**. Si la tablette redémarre directement sur l'Android d'origine, celui-ci risque de remplacer TWRP.
   - ☑ **F. Reset Time** : cochée.
   - ☐ **Re-Partition** : **décochée, impérativement**.
4. Cliquez sur **PDA** (ou **AP** dans les versions récentes d'Odin) et choisissez `twrp-3.6.2_9-0-goya.img.tar`. Ne mettez rien dans PIT, Bootloader, Phone ni CSC.

   | Bouton Odin | Fichier |
   |---|---|
   | **PDA / AP** | `twrp-3.6.2_9-0-goya.img.tar` |
   | PIT, Bootloader, Phone, CSC | **rien** |

5. Cliquez sur **Start**.

**Ce que nous avons observé :** avec Auto Reboot décoché, Odin a affiché **`RESET!`** au lieu de `PASS!`, et la tablette est restée en mode Download. L'installation avait pourtant réussi. Le signe le plus fiable est la ligne `All threads completed. (succeed 1 / failed 0)` dans le journal d'Odin.

---

## 6. Étape 2 : démarrer dans TWRP

1. **Débranchez** le câble USB.
2. Maintenez **Power + Volume bas** jusqu'à ce que l'écran s'éteigne, environ 10 à 15 secondes.
3. **Aussitôt**, maintenez **Volume haut + Home + Power**, et relâchez au logo Samsung.
4. TWRP s'ouvre. S'il propose **« Swipe to Allow Modifications »**, faites glisser pour accepter.

Si la tablette démarre plutôt sur l'Android d'origine, celui-ci a peut-être remplacé TWRP. Refaites l'étape 1.

### TWRP en français

TWRP peut s'afficher en français. Voici les équivalences constatées ou probables :

| Anglais | Français (TWRP) |
|---|---|
| Install | Installer |
| Wipe / Advanced Wipe | Formater (ou Effacer) / Formatage avancé |
| Data | **Données** |
| Internal Storage | Mémoire interne |
| Mount / Enable MTP | Monter / Activer MTP |
| Reboot / System / Power Off | Redémarrer / Système / Éteindre |

Pour repasser TWRP en anglais : **Paramètres**, puis l'icône en forme de globe.

---

## 7. Étape 3 : sauvegardes (conseillé)

Vous pouvez sauvegarder System et Boot avec le menu **Backup** de TWRP, sur la mémoire interne ou sur une carte microSD.

Le plus sûr est de **copier les partitions sensibles sur le PC** avec ADB. Brancher la tablette sous TWRP suffit pour qu'ADB fonctionne :

```powershell
cd C:\tablette\platform-tools
.\adb devices                      # doit afficher : <numéro> recovery
.\adb shell "dd if=/dev/block/mmcblk0p4 of=/tmp/EFS.img"
.\adb pull /tmp/EFS.img
.\adb shell "dd if=/dev/block/mmcblk0p8 of=/tmp/PARAM.img"
.\adb pull /tmp/PARAM.img
```

Comparez ensuite l'empreinte de chaque copie sur la tablette et sur le PC :

- sur la tablette : `adb shell sha256sum /tmp/EFS.img` ;
- sur le PC : `Get-FileHash .\EFS.img`.

La partition **EFS** (`mmcblk0p4`, 20 Mio) contient les identifiants Wi-Fi et Bluetooth de la tablette. La partition **PARAM** (`mmcblk0p8`, 16 Mio) contient les réglages lus par le bootloader (voir §11.1). La table complète des partitions se trouve à l'annexe A.

> Pourquoi `dd` vers `/tmp` puis `adb pull`, plutôt que `adb exec-out ... > fichier` ? Parce que Windows PowerShell 5.1 **corrompt les données binaires** redirigées avec `>`.

---

## 8. Étape 4 : effacer (Wipe)

Dans TWRP, ouvrez **Wipe**, puis **Advanced Wipe** (en français : Formater, puis Formatage avancé) :

- ☑ **Dalvik / ART Cache**
- ☑ **Cache**
- ☑ **Data** (« Données »)
- ☐ **System** : ne pas cocher
- ☐ **Internal Storage** (« Mémoire interne ») : **ne pas cocher**. La ROM et vos sauvegardes s'y trouvent.

Faites ensuite glisser la barre pour lancer l'effacement.

---

## 9. Étape 5 : envoyer et installer la ROM

### Méthode recommandée : ADB (celle qui a fonctionné)

Après le Wipe, **l'Explorateur Windows ne pouvait plus copier de fichiers vers la tablette**. L'appareil « SM-T110 » apparaissait, mais **sans aucun espace de stockage**. ADB, lui, fonctionnait parfaitement :

```powershell
cd C:\tablette\platform-tools
.\adb devices
.\adb push C:\tablette\lineage-14.1-goyawifi-r7.zip /sdcard/Download/
.\adb shell sha256sum /sdcard/Download/lineage-14.1-goyawifi-r7.zip
#   doit afficher 1523a2870cf4e9e49cfd3daa1baa3a144b80954d292c764bfe149aabf36348e5
.\adb shell twrp install /sdcard/Download/lineage-14.1-goyawifi-r7.zip
```

Le transfert prend moins d'une minute (environ 7,7 Mo/s). La commande `twrp install` lance l'installation comme si vous la faisiez depuis l'écran de TWRP. Vous suivez la progression sur la tablette, et le PC affiche :

```
LineageOS 14.1 | r7
Galaxy Tab 3 Lite 7.0
- Checking device
- Verifying package
- Flashing system (about 5 minutes)
- Verifying system
- Flashing kernel
- Done
```

L'installateur n'écrit que les partitions **SYSTEM** (`mmcblk0p15`) et **KERNEL** (`mmcblk0p10`), et il vérifie chacune après l'écriture. Il ne touche ni à la recovery ni aux données.

### Autre méthode : depuis l'écran de TWRP

Copiez le zip dans `Download` sur la tablette, avec l'Explorateur Windows (MTP) ou une carte microSD. Puis, dans TWRP : **Install**, choisissez le zip et faites glisser la barre. L'installation dure jusqu'à 10 minutes, et l'écran peut s'éteindre : n'interrompez rien.

### Google Apps (facultatif)

D'après le README de la ROM, **OpenGApps ARM 7.1 pico** fonctionne. Il faut l'installer **juste après la ROM, avant le premier démarrage**, et de préférence avec un effacement de Data. Nous ne l'avons pas installé : 1 Go de RAM, c'est peu. Avec r7, SELinux est en mode enforcing, et un commentaire du ticket #7 signale que les fichiers ajoutés par OpenGApps via ce TWRP restent sans étiquette SELinux, ce qui fait planter les applications Google.

---

## 10. Étape 6 : premier démarrage

```powershell
.\adb reboot
```

Vous pouvez aussi passer par **Reboot > System** dans TWRP. Si TWRP propose d'installer son application, refusez (« Do Not Install »).

- Le premier démarrage dure **10 à 15 minutes** : la r7 compile les applications au premier lancement, ce qui prend environ 3 minutes.
- L'animation de démarrage peut « planter » au moment de se fermer. C'est connu et sans conséquence.
- **Si la tablette revient dans TWRP environ 13 secondes plus tard**, voyez le §11.1.
- **Si la batterie lâche pendant le premier démarrage** (c'est ce qui nous est arrivé) : rechargez au moins une heure, idéalement avec le chargeur secteur, puis rallumez avec Power seul. Le démarrage reprend. Si la tablette tourne en boucle, effacez de nouveau Dalvik, Cache et Data dans TWRP (en y entrant avec les boutons), puis redémarrez. Pas besoin de réinstaller la ROM.

---

## 11. Problèmes rencontrés et solutions

### 11.1 La tablette redémarre toujours sur TWRP (drapeau `samsung_bootmode_setting.inf`)

**Symptômes :**

- Après l'installation, chaque démarrage ramène dans TWRP, même après une extinction complète et un allumage avec Power seul.
- TWRP réapparaît environ **13 secondes** après le redémarrage. C'est trop rapide pour que LineageOS ait démarré puis planté : c'est le bootloader qui choisit directement la recovery.
- `adb shell cat /proc/cmdline` contient **`recovery_mode=1`**.
- Il n'existe aucun fichier `/cache/recovery/command`, et la ligne « Startup Commands » du journal de TWRP est vide.
- La partition KERNEL est pourtant **identique** au noyau de la ROM :

  ```
  adb shell sha256sum /dev/block/mmcblk0p10
  ```

  renvoie `eaa1067e…72c3`, la valeur de `kernel-partition.img` dans le zip r7.

**Cause.** Ce problème est décrit dans le ticket GitHub **jakaco/lineageos-14.1-goyawifi#7**, et le diagnostic vient d'un de ses commentaires.

La partition **PARAM** (`mmcblk0p8`) contient un petit système de fichiers Samsung appelé « J4FS ». L'un de ses fichiers, **`samsung_bootmode_setting.inf`**, valait **`00 00 00 01`**. Le bootloader Samsung (S-Boot) le lit et force alors le démarrage en recovery : c'est le mode « RECOVERY_BY_PARAM ». Ce drapeau est activé par une demande de **redémarrage en recovery faite depuis le logiciel**, et **TWRP ne l'efface jamais**.

Chez nous, il est probablement apparu après avoir utilisé **Redémarrer > Recovery** dans TWRP pour relancer la connexion USB. Le fichier voisin `recovery_reason` valait `1`.

**⚠️ Ne réutilisez pas les adresses d'une autre tablette.** Le ticket indique que les données du fichier se trouvent à l'adresse `0xce800`. **Sur notre tablette, cette adresse contenait un autre fichier**, `fota_status` (valeur `NORM_BOOT`). Le drapeau était en réalité à **`0xd4800`**. Écrire à l'adresse du ticket aurait abîmé un autre réglage. **Il faut localiser le fichier sur sa propre tablette.**

**Structure observée.** Chaque fichier J4FS occupe deux pages de 0x800 octets :

| Décalage | Contenu |
|---|---|
| page d'en-tête `X` + `0x08` | magic `78 56 34 12` (0x12345678) |
| page d'en-tête `X` + `0x1C` | longueur des données (4 ici) |
| page d'en-tête `X` + `0x20` | nom du fichier (`samsung_bootmode_setting.inf`) |
| page de données `X + 0x800` | copie de l'en-tête dont les **premiers octets sont remplacés par les données** |

Sur notre tablette :

```
en-tête  0x0d4000: 00 50 0d 00 ff ff ff ff 78 56 34 12 ff ff ff ff
données  0x0d4800: 00 00 00 01 ff ff ff ff 78 56 34 12 ff ff ff ff   <- drapeau actif
```

**Correction (depuis TWRP, tablette branchée) :**

1. **Sauvegardez PARAM** sur le PC (§7), et vérifiez que l'empreinte est la même des deux côtés.
2. **Localisez le drapeau** dans la copie, sur le PC, avec le script `scripts/find-bootmode-flag.ps1` (annexe B) :

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\find-bootmode-flag.ps1 -Path .\PARAM.img
   ```

   Le script affiche l'adresse des données (en hexadécimal et en décimal), la valeur actuelle et l'empreinte SHA-256 de la copie. Il ne doit trouver **qu'une seule** entrée, avec la valeur `00 00 00 01`.
3. **Remettez les 4 octets à zéro** avec `scripts/clear-bootmode-flag.sh`. Ce script refuse d'écrire si la partition n'est pas **identique, octet pour octet**, à la copie analysée :

   ```powershell
   .\adb push .\scripts\clear-bootmode-flag.sh /tmp/
   .\adb shell sh /tmp/clear-bootmode-flag.sh <adresse_décimale> <sha256_de_PARAM.img>
   #   exemple sur notre tablette : sh /tmp/clear-bootmode-flag.sh 870400 8dc4…834e
   ```
4. **Vérifiez** : récupérez la nouvelle copie, `/tmp/param-after.bin`, et comparez-la à la sauvegarde. Chez nous, **un seul octet** avait changé : `0x0d4803: 01 -> 00`.

   ```powershell
   .\adb pull /tmp/param-after.bin
   powershell -ExecutionPolicy Bypass -File .\scripts\compare-dumps.ps1 -Before .\PARAM.img -After .\param-after.bin
   ```
5. Redémarrez avec `adb reboot`. 9 secondes plus tard, le PC voyait **LineageOS** (`adb devices` affichait `unauthorized`, ce qui est normal sous Android tant que le PC n'est pas autorisé), et non plus TWRP.

**Pour éviter que ça recommence :** n'entrez dans la recovery qu'avec **Volume haut + Home + Power**.

> Astuce : le `od` de BusyBox fourni par ce TWRP ne connaît pas l'option `-A`. Un script qui lit les octets avec `od -A n -t x1` récupère une valeur vide. C'est pourquoi `clear-bootmode-flag.sh` compare l'empreinte de toute la partition au lieu de lire les octets.

### 11.2 Le PC voit la tablette, mais pas sa mémoire

Après le Wipe de Data, l'appareil MTP « SM-T110 » apparaissait dans Windows **sans espace de stockage**, et la copie échouait. Même la mémoire interne n'était plus lisible. **Solution :** `adb push` (§9). Cocher « Données » dans **Mount**, puis désactiver et réactiver MTP, peut aussi aider, mais nous ne l'avons pas vérifié.

### 11.3 La carte microSD n'affiche que 94 Mo

La carte avait été partitionnée pour un autre appareil, probablement un Raspberry Pi. La tablette n'en voit que la petite première partition, trop petite pour la ROM de 357 Mo. Il faut la reformater entièrement sur un PC, ou passer par ADB.

### 11.4 Impossible de faire cliquer Odin par un programme

Odin 3.07 déclare `requireAdministrator` dans son manifeste. Windows (UIPI) bloque les clics simulés vers une fenêtre lancée en administrateur. Faites les clics à la main.

### 11.5 Le Wi-Fi ne voit pas la box (canaux 12 et 13)

La ROM règle le Wi-Fi sur la région **US**, avec les canaux 1 à 11. En France, activez le débogage USB, autorisez le PC, puis lancez :

```powershell
.\adb shell settings put global wifi_country_code FR
.\adb reboot
```

Ce réglage est facultatif si votre box fonctionne déjà, ce qui était notre cas.

### 11.6 Sortir du mode Download

Maintenez **Power + Volume bas** pendant 10 à 15 secondes, câble débranché. Si ça ne suffit pas, essayez **Power + Home + Volume bas**, ou **Power seul** pendant environ 20 secondes.

---

## 12. Résultat

La tablette fonctionne sous **LineageOS 14.1 r7 (Android 7.1.2)**. Le Wi-Fi et la lecture vidéo (YouTube) ont été vérifiés.

D'après le README de la ROM, fonctionnent aussi :

- l'écran tactile ;
- le Bluetooth ;
- le son ;
- la caméra arrière ;
- le décodage vidéo matériel en 720p ;
- le GPS ;
- la microSD ;
- MTP ;
- la charge ;
- la mise en veille profonde ;
- le root avec Magisk 31.1.

**Limites connues** (README de la ROM) :

- l'animation de démarrage plante en se fermant ;
- le mode USB revient au réglage par défaut à chaque démarrage ;
- l'écriture sur microSD est lente ;
- le Wi-Fi est en région US ;
- le GPS reste parfois muet jusqu'au redémarrage suivant ;
- `ro.debuggable=1`.

**Conseils :**

- Pour YouTube sur 1 Go de RAM, **NewPipe** ou **PipePipe**, depuis **F-Droid**, sont plus légers.
- Gardez une copie de PARAM et d'EFS sur le PC.

---

## 13. Pour aller plus loin : Android 17 (LineageOS 24.0 bêta 4)

Après la 14.1, nous avons installé la **bêta 4 de LineageOS 24.0 (Android 17)**. Elle est développée par *1Jesper1 / Jespert* sur un noyau Linux 4.19, avec le pilote graphique libre etnaviv/Mesa, et partagée sur XDA. **Cette version est expérimentale** :

- SELinux est en mode permissif ;
- elle est signée avec des clés de test publiques ;
- elle n'a pas d'applications Google ;
- F-Droid, Aurora Store, NewPipe et VLC sont préinstallés.

Voici ce que nous avons fait :

1. **Téléchargement :** `goyawifi-24.0-beta4.zip` (1 244 453 836 octets), via le lien Google Drive du sujet XDA. L'archive contient un fichier **`SHA256SUMS`**, et les 6 fichiers étaient intacts :
   - `lineage-24.0-20261218-UNOFFICIAL-goyawifi.zip` : `107dddb5…30a2`
   - `recovery.img` : `1403c574…c1e0`, 12 490 752 octets
2. **Sauvegardes** depuis TWRP, avec ADB : EFS (`mmcblk0p4`), KERNEL (`mmcblk0p10`) et RECOVERY (`mmcblk0p9`, c'est-à-dire TWRP).
3. **Installation de la LineageOS Recovery à la place de TWRP.** Elle est obligatoire, car cette ROM formate les données en **f2fs**, que TWRP 3.6.2 ne sait pas lire. Nous l'avons écrite depuis TWRP, sans Odin :

   ```
   adb push recovery.img /tmp/
   adb shell "dd if=/tmp/recovery.img of=/dev/block/mmcblk0p9 bs=4096 && sync"
   ```

   Ensuite, nous avons relu les 12 490 752 premiers octets de la partition : leur empreinte était la même que celle du fichier.
4. **Démarrage dans la LineageOS Recovery**, avec les boutons : extinction depuis TWRP, puis **Volume haut + Home + Power**.
5. **Factory reset > Format data/factory reset.**
   **Piège :** après le formatage, le menu revient sur **« Reboot system now »**. Un appui sur Power redémarre alors l'ancien système. Descendez d'abord avec les boutons de volume.
6. **Apply update > Apply from ADB**, puis `adb sideload lineage-24.0-20261218-UNOFFICIAL-goyawifi.zip`. La recovery a affiché **« Install completed with status 0 »**.
7. **Reboot system now.** Le premier démarrage montre un **écran noir rétroéclairé pendant plusieurs minutes**, ce qui est normal. Ensuite, le système est **lent au début**, le temps qu'Android finisse son travail en arrière-plan.

Les notes de la bêta 4 précisent qu'une installation complète après effacement **n'avait pas encore été testée** sur la SM-T110. Elle a fonctionné ici.

---

## 14. Journal du projet

1. État des lieux des ROMs existantes. Il n'existe pas d'Android 10 pour la SM-T110. Il existe une LineageOS 14.1 complète sur noyau 3.4, et des portages Android 9 et 17 sur noyau 4.19.
2. Téléchargement de TWRP et de la ROM, et vérification de leurs empreintes.
3. Pilote Samsung : déjà installé. Odin : téléchargé par l'utilisateur ; il exige les droits administrateur, donc les clics ont été faits à la main.
4. Installation de TWRP avec Odin : affichage de `RESET!`, mais installation réussie.
5. Copie de la ROM par MTP : interrompue, puis impossible après le Wipe. La carte microSD (94 Mo) était inutilisable.
6. ADB : `adb push`, vérification de l'empreinte sur la tablette, puis `twrp install` : « Done ».
7. Redémarrage : retour sur TWRP en environ 13 secondes, même à froid. Diagnostic : `recovery_mode=1`, noyau intact, puis ticket #7.
8. Sauvegarde de PARAM et analyse : le drapeau n'était pas à l'adresse indiquée dans le ticket, mais à `0xd4800`. Correction d'un seul octet.
9. LineageOS 14.1 démarre. La batterie lâche au premier démarrage, puis tout se termine sans problème après recharge. Wi-Fi et YouTube fonctionnent.
10. Installation d'Android 17 (bêta 4) : recovery LineageOS, formatage en f2fs, sideload : status 0, démarrage réussi.

---

## 15. Crédits et sources

- **jakaco**, pour LineageOS 14.1 sur SM-T110 : <https://github.com/jakaco/lineageos-14.1-goyawifi>
- Ticket **#7** (boucle vers la recovery, diagnostic PARAM), par *ednahellen* et *dglabella* : <https://github.com/jakaco/lineageos-14.1-goyawifi/issues/7>
- **TeamWin**, pour TWRP : <https://twrp.me/samsung/samsunggalaxytab3lite70.html>
- **1Jesper1 / Jespert**, pour LineageOS 24.0, avec *run4r.ses* (noyau Linux 4.19), l'équipe **samsung-goya** et *notnoelchannel* (sujet XDA) :
  - <https://github.com/1Jesper1/lt02-lineageos>
  - <https://xdaforums.com/t/rom-unofficial-shared-lineageos-24-0-for-the-samsung-galaxy-tab-3-lite-7-0-sm-t110-sm-t111-sm-t210-sm-t211.4811602/>
- **LineageOS** : <https://lineageos.org>
- Google, pour platform-tools (ADB) : <https://developer.android.com/tools/releases/platform-tools>
- Guide rédigé avec l'assistance de **Claude** (IA d'Anthropic), à partir des opérations réellement effectuées.

---

## Annexe A : partitions de la SM-T110 (vues depuis TWRP)

| Nom | Bloc | Rôle |
|---|---|---|
| MRD / MRD_BK | mmcblk0p1 / p2 | — |
| MEP2 | mmcblk0p3 | — |
| **EFS** | **mmcblk0p4** | identifiants de la tablette (**à sauvegarder**) |
| Reserved | mmcblk0p5 | — |
| LOKE_2ND / LOKE_1ST | mmcblk0p6 / p7 | probablement le chargeur de démarrage (**ne jamais toucher**) |
| **PARAM** | **mmcblk0p8** | réglages lus par le bootloader (J4FS, 16 Mio) |
| **RECOVERY** | **mmcblk0p9** | recovery (TWRP), 16 Mio |
| **KERNEL** | **mmcblk0p10** | noyau Android, 16 Mio |
| MODEM / NVM | mmcblk0p11 / p12 | — |
| HIDDEN | mmcblk0p13 | — |
| CACHE | mmcblk0p14 | /cache (ext4) |
| **SYSTEM** | **mmcblk0p15** | /system |
| USER | mmcblk0p16 | /data et mémoire interne (ext4 avec la 14.1, environ 5 Go) |

## Annexe B : scripts

- `scripts/find-bootmode-flag.ps1` : localise `samsung_bootmode_setting.inf` dans une copie de PARAM, sur le PC. Lecture seule.
- `scripts/clear-bootmode-flag.sh` : remet les 4 octets à zéro sur la tablette, seulement si la partition est identique à la copie analysée. Il crée ensuite `/tmp/param-after.bin` pour la vérification.
- `scripts/compare-dumps.ps1` : liste les octets qui diffèrent entre deux copies. Lecture seule.

Les deux scripts PowerShell ont été testés sur les vraies copies de PARAM de notre tablette, avant et après la correction. `clear-bootmode-flag.sh` est une version nettoyée et généralisée du script réellement utilisé : même vérification par empreinte, même écriture avec `dd`, plus une vérification du modèle. Sous cette forme, il n'a pas été relancé sur la tablette.

Lisez ces scripts avant de les utiliser, et adaptez-les si votre tablette diffère.
