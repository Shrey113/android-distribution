# android-distribution

The Hyper-V Android of [ADB Device Manager](https://shrey113.github.io/Adb-Device-Manager-2/index.html) for Windows 11, all in one place: the engine that runs Android, and the Android images it starts.

| Part | What it is | Releases |
|---|---|---|
| DSA engine | Starts Android and shows its apps as Windows windows | [engine](https://github.com/Shrey113/android-distribution/releases?q=engine) |
| Android 17 with ADB Device Manager system | Android 17 with the ADB Device Manager system app | [Android 17](https://github.com/Shrey113/android-distribution/releases?q=android-17) |
| Android 16 with ADB Device Manager system | Android 16 with the same system app | [Android 16](https://github.com/Shrey113/android-distribution/releases?q=android-16) |

All of them are for x86_64 PCs. What is newest is in [version.json](https://github.com/Shrey113/android-distribution/releases/download/images/version.json), which the app reads.

## Install
1. In ADB Device Manager, open the Hyper-V Android setup.
2. Step 2 downloads the engine.
3. Step 3 lists the Android versions. Download the one you want.

The app also shows when a newer engine or image is out. Nothing is downloaded before you press the button.

To download an image without the app, see [Installation](INSTALLATION.md#without-the-app).

## Versions
An image has a version such as **v2.1.1**: made for ADB Device Manager 2.1, and the first image for it. The next one is v2.1.2. Android 17 and Android 16 count on their own.

Each image also has a technical version, such as `17.0.0-16373615-12`: the Android version, the AOSP build and the revision. The engine and the signed lists use that one.

## More
- [Installation](INSTALLATION.md)
- [Downloads and release files](DOWNLOADS.md)
- [Security and verification](SECURITY.md)
- [Changelog](CHANGELOG.md)
