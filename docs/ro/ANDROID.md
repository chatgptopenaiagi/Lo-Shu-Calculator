# Compilare și semnare pe Android

[Lo Shu Calculator](../../README.ro.md)　/　[English](../ANDROID.md) · **Română** · [Deutsch](../de/ANDROID.md)

## Configurație

Pachet `io.github.chatgptopenaiagi.lo_shu_calculator` · versiune 1.0.0, cod 1 · API minim 24 · țintă 36. Folosește JDK 21, Gradle prin scriptul proiectului Flutter, NDK 30.0.16248370 și Build Tools 36.0.0 din SDK-ul ales prin `ANDROID_HOME`. Verifică versiunile instalate înainte de a adăuga componente. Proiectul a folosit platforma 36, iar un modul a cerut și platforma 34. Comanda `flutter build apk --release` din `app/`, fără variabilele de semnare, produce un pachet de test nesemnat. Sistemul de integrare continuă nu are acces la cheile de producție.

## Semnarea unei actualizări pe Windows

Folosește contul Windows inițial și identitatea de semnare existentă. Pune [bundletool-all-1.18.3.jar](https://github.com/google/bundletool/releases/tag/1.18.3) la `.work/bundletool.jar`. Testul verifică suma SHA-256 înainte de utilizare. Din rădăcina proiectului rulează

```powershell
./scripts/Build-Android.ps1
./scripts/Test-Android.ps1 -BundleTool .work/bundletool.jar
```

Scriptul citește un fișier PKCS#12 și o parolă protejată prin Windows DPAPI din `%LOCALAPPDATA%\LoShuCalculator\Signing`, în afara depozitului. Certificatul este autosemnat, RSA 4096. Păstrează separat copii de recuperare criptate ale cheii și parolei. Fișierul DPAPI singur nu permite migrarea pe alt cont. Pregătește și testează recuperarea din contul inițial înainte de schimbarea calculatorului sau a profilului. Nu scrie parola în jurnale și nu include fișierele de semnare în Git.

Doar pentru o aplicație nouă, independentă, alege un identificator distinct și folosește `-CreateKey` o dată, într-un dosar privat nou indicat cu `-SigningDirectory`. Furnizează amprenta publică prin `-Certificate`. Pentru o actualizare păstrează identificatorul, mărește numărul de compilare și respectă [continuitatea semnării](https://developer.android.com/studio/publish/app-signing). O altă cheie împiedică actualizările directe obișnuite.

**Amprenta SHA-256 a certificatului** · `cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617`

## Inspecție și testare

```sh
apksigner verify --verbose --print-certs FILE.apk
zipalign -c -P 16 4 FILE.apk
jarsigner -verify FILE.aab
java -jar .work/bundletool.jar validate --bundle=FILE.aab
```

Distribuția semnată include un APK universal și trei alternative, arm64-v8a, armeabi-v7a și x86_64. Transformă [fișierul AAB](https://developer.android.com/tools/bundletool) într-un set de APK-uri. Testează fiecare variantă pe un emulator curat, autorizat, inclusiv instalarea din pachetul AAB. Selectează explicit seria emulatorului. Nu suprascrie altă instalare pentru a verifica semnătura. Verifică pragul din februarie, modul offline, salvarea, previzualizarea tipăririi și dialogul de partajare. [Rezultate și limite](VERIFICATION.md) · [Instalare](INSTALLATION.md)
