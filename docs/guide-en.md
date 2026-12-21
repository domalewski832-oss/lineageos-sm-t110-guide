# Installing LineageOS 14.1 (Android 7.1.2) on the Samsung Galaxy Tab 3 Lite 7.0 (SM-T110)

*Step-by-step guide and full write-up, including the problems we hit and how we solved them.*

*Version of 21 December 2026.*

---

## Disclaimer

- This guide describes what was done **on one SM-T110 tablet**. The ROM is **unofficial** and **experimental**.
- Installing a custom ROM **erases the tablet's data**. A wrong step can also leave the tablet unusable.
- You do this **at your own risk**. Neither the author of this guide nor the authors of the software it mentions are responsible for any damage.
- **Never flash** a bootloader or a PIT file, and **never** tick "Re-Partition" in Odin.
- This guide is **only for the SM-T110** (Wi-Fi, codename `goyawifi`, or `goya` for TWRP). It does **not** apply to the SM-T111 (3G), the SM-T113, the SM-T116 or the Galaxy Tab 3 7.0 (SM-T210/T211).

---

## 1. Summary

| | |
|---|---|
| Tablet | Samsung Galaxy Tab 3 Lite 7.0 Wi-Fi, **SM-T110** |
| Original system | Android 4.2.2 (Jelly Bean) |
| Installed system | **LineageOS 14.1 r7** (Android 7.1.2), unofficial port by *jakaco* |
| Recovery | official **TWRP 3.6.2_9-0** (codename `goya`) |
| Tools | Odin 3.07, Samsung USB driver, ADB (Google platform-tools) |
| Result | Working tablet: Wi-Fi, sound, video (YouTube) |
| Main difficulty | Boot loop into TWRP, caused by a flag in the **PARAM** partition (see §11.1) |

The main steps:

1. Install **TWRP** with **Odin**.
2. Boot into TWRP **with the buttons**.
3. Wipe **Dalvik / ART Cache**, **Cache** and **Data**.
4. Send the ROM with **`adb push`**, check its hash, then install it.
5. Reboot. If the tablet keeps booting into TWRP, clear the boot-mode flag in PARAM (§11.1).

---

## 2. The tablet

| Spec | Value |
|---|---|
| Model | SM-T110 (Wi-Fi) |
| Codename | `goyawifi` (ROM), `goya` (TWRP) |
| CPU | Marvell PXA986, dual-core Cortex-A9 at 1.2 GHz |
| GPU | Vivante GC1000 |
| RAM | 1 GB |
| Storage | 8 GB (eMMC) + microSD up to 32 GB |
| Screen | 7 inch, 1024 × 600 |

### Button combinations

| Action | Buttons |
|---|---|
| **Download mode** (for Odin) | Tablet off: **Volume Down + Home + Power**, then **Volume Up** to confirm |
| **Recovery** (TWRP) | Tablet off: **Volume Up + Home + Power**, release at the Samsung logo |
| **Force power off** (also from Download mode) | **Power + Volume Down** for 10 to 15 seconds |

> **Golden rule:** enter the recovery **only with the buttons**. Never use a "Reboot to recovery" menu or `adb reboot recovery`. On this tablet, those commands can lock the boot into the recovery (see §11.1).

---

## 3. What you need

### Hardware

- The SM-T110 tablet, **charged above 60 %**. A dead battery during the first boot does no harm, but it costs time.
- A **data** USB cable, ideally plugged into a port at the back of the PC, without a hub.
- A Windows PC. This guide was made on Windows 11.

### Software and files

| Item | Source | File | Size | SHA-256 |
|---|---|---|---|---|
| Samsung USB driver | developer.samsung.com/android-usb-driver | Samsung USB Driver for Mobile Phones (1.7.61 used) | — | — |
| Odin | not officially distributed by Samsung | Odin3 v3.07 (or 3.13 / 3.14) | — | — |
| ADB | dl.google.com/android/repository/platform-tools-latest-windows.zip | platform-tools (signed by Google LLC) | 7.8 MB | — |
| Official TWRP | dl.twrp.me/goya | `twrp-3.6.2_9-0-goya.img.tar` | 10.9 MB | `28fd2dcdd2d5be6eee20a3e2cf920b8244dce839cb0c5624d9feb4719694c0c1` |
| ROM | github.com/jakaco/lineageos-14.1-goyawifi (Releases) | `lineage-14.1-goyawifi-r7.zip` | 357.5 MB (374,869,705 bytes) | `1523a2870cf4e9e49cfd3daa1baa3a144b80954d292c764bfe149aabf36348e5` |

**Check every file** before using it. In Windows PowerShell:

```powershell
Get-FileHash .\lineage-14.1-goyawifi-r7.zip -Algorithm SHA256
Get-FileHash .\twrp-3.6.2_9-0-goya.img.tar -Algorithm SHA256
```

**Notes:**

- The official TWRP for this tablet uses the codename **`goya`**, not `goyawifi`. The ROM's installer accepts it. On twrp.me its status is "Abandoned", but the files can still be downloaded. The `.img.tar` file, which is the one Odin uses, only exists up to version 3.6.2. Version 3.7.0 is only offered as an `.img`.
- Samsung does not officially distribute Odin. If you download it, scan it with your antivirus before running it.
- With Samsung driver 1.7.61, Windows recognises the tablet:
  - in Download mode, as a COM port (`VID_04E8&PID_685D`);
  - in TWRP, with an ADB and an MTP interface (`VID_04E8&PID_6860`).

---

## 4. Preparation

1. Check the model: **Settings > About device**, or the label on the back of the tablet. It must say **SM-T110**.
2. **Copy your photos and files** to the PC.
3. Install the **Samsung USB driver**.
4. Unzip **platform-tools** into a folder, for example `C:\tablet\platform-tools`.
5. Download TWRP and the ROM, then **check their SHA-256 hashes** (§3).

---

## 5. Step 1: install TWRP with Odin

> Odin 3.07 requires **administrator rights**, as stated in its manifest. Windows stops other programs from clicking in a window started as administrator. So **you** do the clicks in Odin.

1. Turn the tablet off. Hold **Volume Down + Home + Power**, then press **Volume Up** to confirm. The tablet is in **Download mode**.
2. Connect it to the PC and start Odin. An **ID:COM** box must light up, for example `COM3`, and the log must show `Added!!`.
3. Set the **Options**:
   - ☐ **Auto Reboot**: **unticked**. If the tablet restarts straight into the stock Android, that system may replace TWRP.
   - ☑ **F. Reset Time**: ticked.
   - ☐ **Re-Partition**: **unticked, always**.
4. Click **PDA** (or **AP** in newer versions of Odin) and select `twrp-3.6.2_9-0-goya.img.tar`. Leave PIT, Bootloader, Phone and CSC empty.

   | Odin button | File |
   |---|---|
   | **PDA / AP** | `twrp-3.6.2_9-0-goya.img.tar` |
   | PIT, Bootloader, Phone, CSC | **nothing** |

5. Click **Start**.

**What we saw:** with Auto Reboot unticked, Odin showed **`RESET!`** instead of `PASS!`, and the tablet stayed in Download mode. The flash had still worked. The most reliable sign is the line `All threads completed. (succeed 1 / failed 0)` in Odin's log.

---

## 6. Step 2: boot into TWRP

1. **Unplug** the USB cable.
2. Hold **Power + Volume Down** until the screen turns off, about 10 to 15 seconds.
3. **Straight away**, hold **Volume Up + Home + Power**, and release at the Samsung logo.
4. TWRP opens. If it offers **"Swipe to Allow Modifications"**, swipe to accept.

If the tablet boots into the stock Android instead, that system may have replaced TWRP. Repeat step 1.

### TWRP in another language

TWRP may start in your system language. This is how the French version matched the English one on our tablet:

| English | French (TWRP) |
|---|---|
| Install | Installer |
| Wipe / Advanced Wipe | Formater (or Effacer) / Formatage avancé |
| Data | **Données** |
| Internal Storage | Mémoire interne |
| Mount / Enable MTP | Monter / Activer MTP |
| Reboot / System / Power Off | Redémarrer / Système / Éteindre |

To switch TWRP to English: **Settings**, then the globe icon.

---

## 7. Step 3: backups (recommended)

You can back up System and Boot with TWRP's **Backup** menu, to internal storage or to a microSD card.

The safest option is to **copy the important partitions to the PC** with ADB. Plugging the tablet in while it is in TWRP is enough for ADB to work:

```powershell
cd C:\tablet\platform-tools
.\adb devices                      # must show: <serial> recovery
.\adb shell "dd if=/dev/block/mmcblk0p4 of=/tmp/EFS.img"
.\adb pull /tmp/EFS.img
.\adb shell "dd if=/dev/block/mmcblk0p8 of=/tmp/PARAM.img"
.\adb pull /tmp/PARAM.img
```

Then compare the hash of each copy on the tablet and on the PC:

- on the tablet: `adb shell sha256sum /tmp/EFS.img`;
- on the PC: `Get-FileHash .\EFS.img`.

The **EFS** partition (`mmcblk0p4`, 20 MiB) holds the tablet's Wi-Fi and Bluetooth identifiers. The **PARAM** partition (`mmcblk0p8`, 16 MiB) holds settings read by the bootloader (see §11.1). The full partition table is in Appendix A.

> Why `dd` to `/tmp` then `adb pull`, rather than `adb exec-out ... > file`? Because Windows PowerShell 5.1 **corrupts binary data** redirected with `>`.

---

## 8. Step 4: wipe

In TWRP, open **Wipe**, then **Advanced Wipe**:

- ☑ **Dalvik / ART Cache**
- ☑ **Cache**
- ☑ **Data**
- ☐ **System**: do not tick
- ☐ **Internal Storage**: **do not tick**. The ROM and your backups are stored there.

Then swipe the bar to start the wipe.

---

## 9. Step 5: send and install the ROM

### Recommended method: ADB (the one that worked)

After the Data wipe, **Windows Explorer could no longer copy files to the tablet**. The "SM-T110" device showed up, but **with no storage at all**. ADB, on the other hand, worked perfectly:

```powershell
cd C:\tablet\platform-tools
.\adb devices
.\adb push C:\tablet\lineage-14.1-goyawifi-r7.zip /sdcard/Download/
.\adb shell sha256sum /sdcard/Download/lineage-14.1-goyawifi-r7.zip
#   must print 1523a2870cf4e9e49cfd3daa1baa3a144b80954d292c764bfe149aabf36348e5
.\adb shell twrp install /sdcard/Download/lineage-14.1-goyawifi-r7.zip
```

The transfer takes less than a minute (about 7.7 MB/s). The `twrp install` command starts the installation just as if you did it from the TWRP screen. You can follow the progress on the tablet, and the PC shows:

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

The installer only writes the **SYSTEM** (`mmcblk0p15`) and **KERNEL** (`mmcblk0p10`) partitions, and checks each one after writing. It does not touch the recovery or your data.

### Other method: from the TWRP screen

Copy the zip to `Download` on the tablet, with Windows Explorer (MTP) or a microSD card. Then, in TWRP: **Install**, select the zip and swipe. Installation takes up to 10 minutes, and the screen may turn off: do not interrupt it.

### Google Apps (optional)

According to the ROM's README, **OpenGApps ARM 7.1 pico** works. It has to be installed **right after the ROM, before the first boot**, ideally with a Data wipe. We did not install it: 1 GB of RAM is not much. With r7, SELinux is enforcing, and a comment on issue #7 reports that files added by OpenGApps through this TWRP stay without an SELinux label, which makes Google apps crash.

---

## 10. Step 6: first boot

```powershell
.\adb reboot
```

You can also use **Reboot > System** in TWRP. If TWRP offers to install its app, decline ("Do Not Install").

- The first boot takes **10 to 15 minutes**: r7 compiles the apps on first boot, which takes about 3 minutes.
- The boot animation may "crash" as it closes. This is a known, harmless issue.
- **If the tablet comes back to TWRP about 13 seconds later**, see §11.1.
- **If the battery dies during the first boot** (it happened to us): charge for at least an hour, ideally with the wall charger, then turn it on with Power alone. The boot resumes. If the tablet then boot-loops, wipe Dalvik, Cache and Data again in TWRP (entered with the buttons), then reboot. There is no need to reinstall the ROM.

---

## 11. Problems we hit and how we solved them

### 11.1 The tablet always boots into TWRP (`samsung_bootmode_setting.inf` flag)

**Symptoms:**

- After installation, every boot ends up in TWRP, even after a full power-off and a start with Power alone.
- TWRP comes back about **13 seconds** after the reboot. That is too fast for LineageOS to have started and crashed: the bootloader is choosing the recovery directly.
- `adb shell cat /proc/cmdline` contains **`recovery_mode=1`**.
- There is no `/cache/recovery/command` file, and the "Startup Commands" line of the TWRP log is empty.
- Yet the KERNEL partition is **identical** to the ROM's kernel:

  ```
  adb shell sha256sum /dev/block/mmcblk0p10
  ```

  returns `eaa1067e…72c3`, the hash of `kernel-partition.img` in the r7 zip.

**Cause.** This problem is described in GitHub issue **jakaco/lineageos-14.1-goyawifi#7**, and the diagnosis comes from one of its comments.

The **PARAM** partition (`mmcblk0p8`) holds a small Samsung file system called "J4FS". One of its files, **`samsung_bootmode_setting.inf`**, held **`00 00 00 01`**. The Samsung bootloader (S-Boot) reads it and then forces a recovery boot: the "RECOVERY_BY_PARAM" mode. The flag is set by a **reboot-to-recovery request made by software**, and **TWRP never clears it**.

On our tablet, it most likely appeared after we used **Reboot > Recovery** in TWRP to restart the USB connection. The neighbouring `recovery_reason` file held `1`.

**⚠️ Do not reuse another tablet's offsets.** The issue gives the file's data at offset `0xce800`. **On our tablet, that offset held a different file**, `fota_status` (value `NORM_BOOT`). The flag was actually at **`0xd4800`**. Writing at the offset from the issue would have damaged another setting. **You must locate the file on your own tablet.**

**Layout we observed.** Each J4FS file uses two 0x800-byte pages:

| Offset | Content |
|---|---|
| header page `X` + `0x08` | magic `78 56 34 12` (0x12345678) |
| header page `X` + `0x1C` | data length (4 here) |
| header page `X` + `0x20` | file name (`samsung_bootmode_setting.inf`) |
| data page `X + 0x800` | copy of the header whose **first bytes are replaced by the data** |

On our tablet:

```
header  0x0d4000: 00 50 0d 00 ff ff ff ff 78 56 34 12 ff ff ff ff
data    0x0d4800: 00 00 00 01 ff ff ff ff 78 56 34 12 ff ff ff ff   <- flag set
```

**Fix (from TWRP, tablet plugged in):**

1. **Back up PARAM** to the PC (§7), and check that the hash is the same on both sides.
2. **Locate the flag** in the copy, on the PC, with `scripts/find-bootmode-flag.ps1` (Appendix B):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\find-bootmode-flag.ps1 -Path .\PARAM.img
   ```

   The script prints the data offset (in hex and decimal), the current value and the SHA-256 of the copy. It must find **exactly one** entry, with the value `00 00 00 01`.
3. **Zero the 4 bytes** with `scripts/clear-bootmode-flag.sh`. The script refuses to write unless the partition is **byte-for-byte identical** to the analysed copy:

   ```powershell
   .\adb push .\scripts\clear-bootmode-flag.sh /tmp/
   .\adb shell sh /tmp/clear-bootmode-flag.sh <decimal_offset> <sha256_of_PARAM.img>
   #   on our tablet, for example: sh /tmp/clear-bootmode-flag.sh 870400 8dc4…834e
   ```
4. **Check**: pull the new copy, `/tmp/param-after.bin`, and compare it with the backup. On our tablet, **exactly one byte** had changed: `0x0d4803: 01 -> 00`.

   ```powershell
   .\adb pull /tmp/param-after.bin
   powershell -ExecutionPolicy Bypass -File .\scripts\compare-dumps.ps1 -Before .\PARAM.img -After .\param-after.bin
   ```
5. Reboot with `adb reboot`. Nine seconds later the PC saw **LineageOS** (`adb devices` showed `unauthorized`, which is normal under Android until the PC is authorised), not TWRP.

**To keep it from happening again:** only enter the recovery with **Volume Up + Home + Power**.

> Tip: the BusyBox `od` shipped with this TWRP does not know the `-A` option. A script that reads the bytes with `od -A n -t x1` gets an empty value. That is why `clear-bootmode-flag.sh` compares the hash of the whole partition instead of reading the bytes.

### 11.2 The PC sees the tablet but not its storage

After the Data wipe, the "SM-T110" MTP device showed up in Windows **with no storage**, and copying failed. Even the internal storage could no longer be read. **Fix:** `adb push` (§9). Ticking "Data" under **Mount**, then turning MTP off and on again, may also help, but we did not check it.

### 11.3 The microSD card shows only 94 MB

The card had been partitioned for another device, probably a Raspberry Pi. The tablet only sees the small first partition, which is too small for the 357 MB ROM. Reformat the whole card on a PC, or use ADB.

### 11.4 Odin cannot be clicked by a program

Odin 3.07 declares `requireAdministrator` in its manifest. Windows (UIPI) blocks simulated clicks sent to a window started as administrator. Do the clicks by hand.

### 11.5 Wi-Fi cannot see the router (channels 12 and 13)

The ROM sets Wi-Fi to the **US** region, with channels 1 to 11. Outside the US, turn on USB debugging, authorise the PC, then run (with your country code):

```powershell
.\adb shell settings put global wifi_country_code FR
.\adb reboot
```

This is optional if your router already works, which was our case.

### 11.6 Leaving Download mode

Hold **Power + Volume Down** for 10 to 15 seconds, with the cable unplugged. If that is not enough, try **Power + Home + Volume Down**, or **Power alone** for about 20 seconds.

---

## 12. Result

The tablet runs **LineageOS 14.1 r7 (Android 7.1.2)**. Wi-Fi and video playback (YouTube) were checked.

According to the ROM's README, these also work:

- the touchscreen;
- Bluetooth;
- sound;
- the rear camera;
- 720p hardware video decoding;
- GPS;
- microSD;
- MTP;
- charging;
- deep sleep;
- root with Magisk 31.1.

**Known issues** (ROM README):

- the boot animation crashes as it closes;
- the USB mode goes back to its default after each boot;
- writing to microSD is slow;
- Wi-Fi is set to the US region;
- GPS sometimes stays silent until the next reboot;
- `ro.debuggable=1`.

**Tips:**

- For YouTube on 1 GB of RAM, **NewPipe** or **PipePipe**, from **F-Droid**, are lighter.
- Keep a copy of PARAM and EFS on the PC.

---

## 13. Going further: Android 17 (LineageOS 24.0 beta 4)

After 14.1, we installed **LineageOS 24.0 beta 4 (Android 17)**. It is developed by *1Jesper1 / Jespert* on a Linux 4.19 kernel, with the free etnaviv/Mesa graphics driver, and shared on XDA. **This version is experimental**:

- SELinux is permissive;
- it is signed with public test keys;
- it has no Google apps;
- F-Droid, Aurora Store, NewPipe and VLC are preinstalled.

This is what we did:

1. **Download:** `goyawifi-24.0-beta4.zip` (1,244,453,836 bytes), from the Google Drive link in the XDA thread. The archive contains a **`SHA256SUMS`** file, and all 6 files were intact:
   - `lineage-24.0-20261218-UNOFFICIAL-goyawifi.zip`: `107dddb5…30a2`
   - `recovery.img`: `1403c574…c1e0`, 12,490,752 bytes
2. **Backups** from TWRP, with ADB: EFS (`mmcblk0p4`), KERNEL (`mmcblk0p10`) and RECOVERY (`mmcblk0p9`, that is, TWRP).
3. **Installing the LineageOS Recovery in place of TWRP.** It is required, because this ROM formats data as **f2fs**, which TWRP 3.6.2 cannot read. We wrote it from TWRP, without Odin:

   ```
   adb push recovery.img /tmp/
   adb shell "dd if=/tmp/recovery.img of=/dev/block/mmcblk0p9 bs=4096 && sync"
   ```

   We then read back the first 12,490,752 bytes of the partition: their hash matched the file's.
4. **Booting into the LineageOS Recovery** with the buttons: power off from TWRP, then **Volume Up + Home + Power**.
5. **Factory reset > Format data/factory reset.**
   **Pitfall:** after formatting, the menu goes back to **"Reboot system now"**. Pressing Power then reboots the old system. Move down with the volume buttons first.
6. **Apply update > Apply from ADB**, then `adb sideload lineage-24.0-20261218-UNOFFICIAL-goyawifi.zip`. The recovery showed **"Install completed with status 0"**.
7. **Reboot system now.** The first boot shows a **backlit black screen for several minutes**, which is normal. After that, the system is **slow at first**, while Android finishes its background work.

The beta 4 notes say that a full install after a wipe **had not been tested yet** on the SM-T110. It worked here.

---

## 14. Project log

1. Survey of the existing ROMs. There is no Android 10 build for the SM-T110. There is a complete LineageOS 14.1 on a 3.4 kernel, and Android 9 and 17 ports on a 4.19 kernel.
2. Downloaded TWRP and the ROM, and checked their hashes.
3. Samsung driver: already installed. Odin: downloaded by the tablet's owner; it requires administrator rights, so the clicks were made by hand.
4. Installed TWRP with Odin: `RESET!` was shown, but the flash worked.
5. Copying the ROM over MTP: interrupted, then impossible after the wipe. The microSD card (94 MB) could not be used.
6. ADB: `adb push`, hash check on the tablet, then `twrp install`: "Done".
7. Reboot: back to TWRP in about 13 seconds, even from cold. Diagnosis: `recovery_mode=1`, kernel intact, then issue #7.
8. PARAM backup and analysis: the flag was not at the offset given in the issue, but at `0xd4800`. Fixed by changing a single byte.
9. LineageOS 14.1 boots. The battery died during the first boot, then everything finished fine after charging. Wi-Fi and YouTube work.
10. Installed Android 17 (beta 4): LineageOS recovery, f2fs format, sideload: status 0, booted.

---

## 15. Credits and sources

- **jakaco**, for LineageOS 14.1 on the SM-T110: <https://github.com/jakaco/lineageos-14.1-goyawifi>
- Issue **#7** (recovery boot loop, PARAM diagnosis), by *ednahellen* and *dglabella*: <https://github.com/jakaco/lineageos-14.1-goyawifi/issues/7>
- **TeamWin**, for TWRP: <https://twrp.me/samsung/samsunggalaxytab3lite70.html>
- **1Jesper1 / Jespert**, for LineageOS 24.0, with *run4r.ses* (Linux 4.19 kernel), the **samsung-goya** team and *notnoelchannel* (XDA thread):
  - <https://github.com/1Jesper1/lt02-lineageos>
  - <https://xdaforums.com/t/rom-unofficial-shared-lineageos-24-0-for-the-samsung-galaxy-tab-3-lite-7-0-sm-t110-sm-t111-sm-t210-sm-t211.4811602/>
- **LineageOS**: <https://lineageos.org>
- Google, for platform-tools (ADB): <https://developer.android.com/tools/releases/platform-tools>
- Guide written with the help of **Claude** (Anthropic's AI), from the operations actually carried out.

---

## Appendix A: SM-T110 partitions (as seen from TWRP)

| Name | Block | Role |
|---|---|---|
| MRD / MRD_BK | mmcblk0p1 / p2 | — |
| MEP2 | mmcblk0p3 | — |
| **EFS** | **mmcblk0p4** | tablet identifiers (**back it up**) |
| Reserved | mmcblk0p5 | — |
| LOKE_2ND / LOKE_1ST | mmcblk0p6 / p7 | probably the bootloader (**never touch**) |
| **PARAM** | **mmcblk0p8** | settings read by the bootloader (J4FS, 16 MiB) |
| **RECOVERY** | **mmcblk0p9** | recovery (TWRP), 16 MiB |
| **KERNEL** | **mmcblk0p10** | Android kernel, 16 MiB |
| MODEM / NVM | mmcblk0p11 / p12 | — |
| HIDDEN | mmcblk0p13 | — |
| CACHE | mmcblk0p14 | /cache (ext4) |
| **SYSTEM** | **mmcblk0p15** | /system |
| USER | mmcblk0p16 | /data and internal storage (ext4 with 14.1, about 5 GB) |

## Appendix B: scripts

- `scripts/find-bootmode-flag.ps1`: locates `samsung_bootmode_setting.inf` in a PARAM copy, on the PC. Read-only.
- `scripts/clear-bootmode-flag.sh`: zeroes the 4 bytes on the tablet, only if the partition is identical to the analysed copy. It then writes `/tmp/param-after.bin` for the check.
- `scripts/compare-dumps.ps1`: lists the bytes that differ between two copies. Read-only.

Both PowerShell scripts were tested on the real PARAM copies from our tablet, before and after the fix. `clear-bootmode-flag.sh` is a cleaned-up, generalised version of the script actually used: same hash check, same `dd` write, plus a model check. In this form, it has not been run on the tablet again.

Read these scripts before using them, and adapt them if your tablet differs.
