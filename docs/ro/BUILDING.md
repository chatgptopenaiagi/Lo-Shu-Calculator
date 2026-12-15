# Compilare din surse

[Lo Shu Calculator](../../README.ro.md)　/　[English](../BUILDING.md) · **Română** · [Deutsch](../de/BUILDING.md)

Folosește depozitul sau extrage întreaga arhivă cu surse. Dacă nu se indică altfel, rulează comenzile din rădăcina proiectului. Alege Python 3.13, PowerShell 7.3+, Git, Flutter 3.50.2 cu Dart 3.14.2 și unelte native pentru platforma dorită. [Mediul](ENVIRONMENT.md) prezintă versiunile folosite. Pregătirea inițială descarcă dependențele prin rețea. Aplicația instalată calculează offline.

## Pregătire și teste

În PowerShell pe Windows, cu Python 3.13 selectat, rulează

```powershell
python -m venv .venv
./.venv/Scripts/Activate.ps1
python -m pip install -r requirements-dev.txt
flutter --version
flutter doctor -v
./scripts/Test-All.ps1
./scripts/Build-Python.ps1
```

Pe Linux folosește `python3.13 -m venv .venv` și `source .venv/bin/activate` în Bash. Apelează fiecare fișier PowerShell cu `pwsh -File`. Compilarea Python folosește mediul activ și generează un wheel din distribuția sursă. Testul îl instalează într-un mediu temporar separat, fără acces la un index de pachete. Nu copia mediile virtuale de pe un sistem pe altul.

## Pornirea aplicației

```sh
cd app
flutter pub get --enforce-lockfile
flutter devices
flutter run -d windows
```

Înlocuiește `windows` cu `linux` sau cu identificatorul unui emulator autorizat pentru test. Păstrează `app/pubspec.lock` și calea relativă către `shared/`. Pentru testele numerice folosește `python -m pytest -q` din rădăcină și `flutter test test/annual_test.dart` din `app/`.

## Pachete native

* [Windows](WINDOWS.md) descrie executabilul, bibliotecile locale, NSIS și arhiva portabilă.
* [Android](ANDROID.md) explică SDK-ul, semnarea și verificarea separată pe emulator.
* [Linux](LINUX.md) prezintă compilarea în Docker pe fiecare arhitectură, arhivele, pachetul Debian și componentele AppImage.

Pe un sistem Windows pregătit cu Docker, identitatea de semnare existentă și bundletool, `./scripts/Build-All.ps1 -BundleTool .work/bundletool.jar` rulează scripturile componentelor. Pachetele locale ajung în `dist/`. Operatorul controlează instalarea pe dispozitive și publicarea. [Arhitectură](ARCHITECTURE.md) · [Verificare](VERIFICATION.md) · [Publicare](RELEASE.md)
