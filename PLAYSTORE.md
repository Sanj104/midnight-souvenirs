# Putting Midnight Souvenirs on the Play Store

The game is ready for phones: touch buttons, landscape, Back button, icon, saving, and a lighter picture on small devices.
A test app was built and played on an Android 16 phone emulator. **It was not tested on a real phone yet. Please do that first.**

## 1. Try it on your own phone
1. In a terminal, with Java 17 (`JAVA_HOME`) and the Android SDK (`ANDROID_HOME`) installed, run
   `bash tools/v2/android.sh <godot program> <android_debug.apk from the Godot 4.5.2 export templates> MidnightSouvenirs-test.apk`
2. Send the file to your phone, open it, and allow the installation.
3. Play one day and one night. Look at the speed, the size of the buttons and the heat of the phone.

This test app is signed with a throwaway key. It cannot go to the Play Store.

## 2. Things only the owner can do
| What | Why |
|---|---|
| A Google Play developer account | Google asks for a one-time fee and your identity. |
| Your secret signing key | It proves that updates come from you. **Never put it on GitHub and never lose it.** |
| The app's permanent name | `com.midnightsouvenirs.game` is set in `tools/export_presets.cfg`. It can never change after the first upload. |
| A privacy policy link and the content rating form | Every app needs them. This game collects nothing and has no ads. |

Make the key with this command. It asks you for a password; keep both safe:

    keytool -genkeypair -v -keystore midnight-release.keystore -alias midnight -keyalg RSA -keysize 2048 -validity 10000

## 3. Build the store file (.aab)
1. Open `game/project.godot` in Godot 4.5.2.
2. *Project > Install Android Build Template*.
3. *Project > Export > Android*: switch on *Use Gradle Build*, set *Export Format* to **AAB**, set *Target SDK* to **36**.
   Google refuses new apps below level 36 since 31 August 2026.
4. Under *Keystore*, choose your release key.
5. Export with *Export With Debug* switched **off**.

The engine files already follow Google's 16 KB memory page rule (checked on 26 December 2026).

## 4. Upload
1. Start with *Internal testing* and install the game from the Play Store on your own phones.
2. A personal account opened after 13 November 2023 needs a *closed test* with at least **12 testers for 14 days in a row**
   before Google lets you publish for everyone. Ask friends early.
3. Pictures for the store page are in `store/`. Google takes up to 8 phone pictures, so choose your favourites.

Official pages:
- Target level: https://support.google.com/googleplay/android-developer/answer/11926878
- Testing rule: https://support.google.com/googleplay/android-developer/answer/14151465
- Godot and Android: https://docs.godotengine.org/en/latest/getting_started/workflow/export/exporting_for_android.html
