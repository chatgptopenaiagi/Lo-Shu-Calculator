# Android bauen und signieren

[Lo Shu Calculator](../../README.de.md)　/　[English](../ANDROID.md) · [Română](../ro/ANDROID.md) · **Deutsch**

## Konfiguration

Paket `io.github.chatgptopenaiagi.lo_shu_calculator` · Version 1.0.0, Code 1 · mindestens API 24 · Ziel 36. Verwende JDK 21, den von Flutter verwalteten Gradle-Wrapper, NDK 30.0.16248370 und Build Tools 36.0.0 im über `ANDROID_HOME` ausgewählten SDK. Prüfe vor dem Ergänzen von Komponenten die vorhandenen Versionen. Das Projekt nutzte Plattform 36. Ein Plugin benötigte zusätzlich Plattform 34. Ohne Signaturvariablen erzeugt `flutter build apk --release` im Ordner `app/` ein unsigniertes Testpaket. Die CI besitzt keine produktiven Signierschlüssel.

## Aktualisierung unter Windows signieren

Verwende das ursprüngliche Windows-Konto und die bestehende Signaturidentität. Lege [bundletool-all-1.18.3.jar](https://github.com/google/bundletool/releases/tag/1.18.3) unter `.work/bundletool.jar` ab. Der Test prüft vorab die SHA-256-Summe. Starte im Projektstamm

```powershell
./scripts/Build-Android.ps1
./scripts/Test-Android.ps1 -BundleTool .work/bundletool.jar
```

Das Skript liest eine PKCS#12-Datei und ein über Windows DPAPI geschütztes Passwort aus `%LOCALAPPDATA%\LoShuCalculator\Signing` außerhalb des Projektordners. Das Zertifikat ist selbstsigniert, RSA 4096. Bewahre verschlüsselte Sicherungen von Schlüssel und Passwort getrennt auf. Die DPAPI-Datei allein reicht für den Wechsel zu einem anderen Konto nicht aus. Plane und prüfe die Wiederherstellung im ursprünglichen Konto vor einem Rechner- oder Profilwechsel. Protokolliere keine Passwörter und übernimm keine Signaturdateien in Git.

Nur für eine neue, eigenständige Anwendung wähle eine andere Kennung und verwende `-CreateKey` einmal mit einem neuen privaten Verzeichnis über `-SigningDirectory`. Übergebe dem Test den öffentlichen Fingerabdruck über `-Certificate`. Behalte bei einem Update die App-ID bei, erhöhe die Buildnummer und erhalte die [Signaturidentität](https://developer.android.com/studio/publish/app-signing). Ein anderer Schlüssel verhindert übliche direkte Updates.

**Öffentlicher SHA-256-Fingerabdruck** · `cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617`

## Prüfen und testen

```sh
apksigner verify --verbose --print-certs FILE.apk
zipalign -c -P 16 4 FILE.apk
jarsigner -verify FILE.aab
java -jar .work/bundletool.jar validate --bundle=FILE.aab
```

Die signierte Ausgabe enthält eine universelle APK und drei Alternativen für arm64-v8a, armeabi-v7a und x86_64. Aus dem [AAB](https://developer.android.com/tools/bundletool) muss ein APK-Satz erzeugt werden. Prüfe jede Variante auf einem freigegebenen, leeren Emulator, auch die aus dem Bundle erzeugte Installation. Gib die Seriennummer ausdrücklich an. Überschreibe zur Signaturprüfung keine andere Installation. Prüfe Februargrenze, Offlinebetrieb, Dateierstellung, Druckvorschau und Freigabedialog. [Ergebnisse und Grenzen](VERIFICATION.md) · [Installation](INSTALLATION.md)
