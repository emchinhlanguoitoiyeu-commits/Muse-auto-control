# Windows + Android setup

1. Install Android Studio from the official Android developer site.
2. During setup, install Android SDK Platform 37 and Android SDK Build Tools.
3. Install Git for Windows.
4. Unzip this repository.
5. Open Android Studio -> Open -> select the `android` folder.
6. Accept Gradle sync prompts.
7. Start the backend in PowerShell using the commands in the root README.
8. Run the app on an emulator. Use `http://10.0.2.2:8000` as API URL.
9. On a physical Android phone, use the PC's LAN IPv4 address and keep both devices on the same trusted Wi-Fi.
10. Do not use HTTP across public Wi-Fi or the internet. Production requires HTTPS.

If Gradle sync reports a missing Gradle wrapper, use Android Studio's Gradle sync/import wizard to generate the wrapper for Gradle 9.6.0, or install Gradle 9.6.0 and run `gradle wrapper --gradle-version 9.6.0` from the `android` directory.
