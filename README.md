# BOOX Go 10.3 (Gen 1) stock ROM

The original BOOX firmware for the first-generation Go 10.3 (Go103), ready to flash. Use it to return a tablet to the stock system.

| | |
|---|---|
| 📱 Device | BOOX Go 10.3 **Gen 1** (`Go103`) only |
| 🤖 Android | 12 |
| 🏷️ BOOX version | 4.2, build `2026-05-19_22-31_4.2-rel_0519_c76f35ce8` |

- ✅ **Unmodified:** every image passes BOOX's own Android Verified Boot signatures.
- 🧹 **Clean:** contains no user data, accounts, serial numbers or encryption keys.
- 🛡️ **Checks first:** the installer verifies the images and the tablet before it changes anything.

> [!CAUTION]
> This ROM is **only for the original Go 10.3 (Gen 1)**. Do **not** flash it on the Go 10.3 Gen 2, the Go 10.3 Lumi, a Go Color or any other BOOX model. It could stop the tablet from starting.

> [!WARNING]
> Flashing **erases everything** on the tablet. The installer has not been tested on a real tablet yet, only on a simulated one. Back up your tablet first.

## Before you start

Check that you have the Gen 1. With the tablet connected and running normally, this should print `Go103`:

```sh
adb shell getprop ro.product.model
```

You need:

- A Mac or Linux computer. Windows is not supported.
- [Android Platform Tools](https://developer.android.com/tools/releases/platform-tools), which provide `adb` and `fastboot`.
- A USB cable, and the tablet charged above 50%.
- USB debugging turned on in the tablet's developer options.

## Install the stock ROM

1. Download `go103-2026-05-19_22-31_4.2-rel_0519_c76f35ce8.tar.xz` from the [latest release](https://github.com/alexstyl/boox-go103-stock-rom/releases/latest).

2. Unpack it:

   ```sh
   tar -xf go103-2026-05-19_22-31_4.2-rel_0519_c76f35ce8.tar.xz
   cd go103-2026-05-19_22-31_4.2-rel_0519_c76f35ce8
   ```

3. Connect the tablet and restart it into fastbootd, the mode used for flashing. Accept the USB debugging prompt if the tablet shows one:

   ```sh
   adb reboot fastboot
   ```

4. Flash the ROM, and type `erase` when asked:

   ```sh
   ./flash-all.sh
   ```

The tablet restarts when it is done. The first start takes several minutes.

## What gets flashed

The installer writes `system`, `system_ext`, `product`, `vendor`, `boot`, `dtbo`, `recovery`, `vbmeta` and `vbmeta_system` to the active slot, and removes the system partitions of the other slot to make room. It then erases `userdata` and `metadata`.

The bootloader, modem firmware and calibration data are not included and are left unchanged.

## Troubleshooting

**`no tablet in fastboot mode`**: run `fastboot devices`. If nothing is listed, check the cable and run `adb reboot fastboot` again.

**`the tablet is in the bootloader`**: run `fastboot reboot fastboot`, then start the installer again.

**`a system update is pending`**: start the tablet normally, let the update finish, then try again.

**`this firmware is only for the Go103`**: you have a different model. Do not flash this ROM on it.

**`an image is damaged`**: download and unpack the release again.

**More than one device is connected**: choose the tablet by its serial number from `fastboot devices`:

```sh
ANDROID_SERIAL=<serial> ./flash-all.sh
```

**Flashing stopped early**: do not restart the tablet. Keep it connected, fix the problem and run `./flash-all.sh` again.
