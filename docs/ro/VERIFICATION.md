# Verificarea versiunii 1.0.0

[Lo Shu Calculator](../../README.ro.md)　/　[English](../VERIFICATION.md) · **Română** · [Deutsch](../de/VERIFICATION.md)

Pagina descrie testele locale de acceptanță. [Integrarea continuă](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) reconstruiește separat sursele. [Fluxul versiunii publice](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/release.yml) verifică fișierele publicate. Compilarea pe un sistem de test nu certifică toate dispozitivele.

## Rezultate matematice

* **PASS** · [Toate cele 3.652.059 de date](../../reports/verification/cross-check.json) de la 0001-01-01 la 9999-12-31. Dart produce pentru fiecare dată anul ajustat, numărul și ziua săptămânii. Python verifică fluxul prin ordinale gregoriene, regula primelor 34 de zile, formula modulară și reducerea independentă a cifrelor. Intervalul ajustat include anul zero. [Vectorii de referință](../../shared/test-vectors/annual.json) acoperă și date nevalide, secole timpurii, pragul 3/4 februarie și exemplele furnizate.
* **PASS** · 838 de perechi de ani și deplasări cu semn, comune ambelor implementări, până la 10.000 de cifre, plus proprietăți generate, toate pragurile anuale și cele opt simetrii ale pătratului. Domeniul întregilor este infinit și s-au verificat eșantioane. Ambele implementări au întors 2 pentru o valoare negativă cu un milion de cifre. [Măsurătorile](../../reports/benchmarks/decimal.json) cronometrează calculul modular în memorie după două rulări de încălzire. Sunt excluse interpretarea datelor calendaristice, pornirea, operațiile de intrare și ieșire și afișarea.
* **PASS** · 145 de teste Python și 22 de teste Flutter. Se verifică cele 27 de profiluri localizate, substituțiile, etichetele de accesibilitate, contrastul, ordinea tastaturii, textul mărit, ferestrele înguste și orizontale, marcajele comune, schimbarea limbii, paginarea anilor și formatele de raport. O evaluare completă cu cititor de ecran rămâne deschisă.

## Pachete și documente

* **PASS** · [30 de rapoarte în 6 formate](../../reports/verification/exports.json), 180 de fișiere, 90 de pagini PDF A4 și 6 tabele JSON/CSV. Cititoare independente verifică texte, imagini, fonturi încorporate, margini, scheme, protecția celulelor și anii lungi. Exemple PDF și DOCX au fost inspectate vizual. Rândurile din DOCX depind de editor.
* **PASS** · [Raportul platformelor](../../reports/verification/platforms.json) identifică exact cele 13 fișiere verificate. Pe Windows 11 x64 au reușit înregistrarea, dezinstalarea cu păstrarea unui fișier suplimentar și pornirea portabilă. Ambele variante au rulat testul intern. Pachetul wheel a fost construit din distribuția sursă și instalat offline într-un mediu Python 3.13 nou.
* **PASS** · Ubuntu 24.04 în containere izolate. Ambele arhive tar au pornit sub Xvfb fără rețea. ARM64 a rulat prin QEMU. Pachetul DEB x86_64 a fost instalat într-un container temporar. AppImage a folosit extragerea la pornire. Tipărirea în fișier și salvarea unui PDF pentru partajare au produs rapoarte lizibile.
* **PASS** · Cele patru APK-uri și pachetul AAB au semnătura așteptată. Emulatorul Android 17 a rulat APK-ul universal, x86_64, arm64-v8a prin traducere și o instalare generată din AAB. Android 11 a rulat armeabi-v7a prin traducere. Selectorul de fișiere a salvat un DOCX. Previzualizarea și dialogul de partajare s-au deschis.
* **PARTIAL** · Tipărirea și partajarea au fost testate până la interfața sistemului. **SKIPPED** · Niciun raport nu a fost trimis unui destinatar extern sau unei imprimante fizice. **UNVERIFIED** · Windows 10, telefoane inclusiv Vivo V50 Lite 5G, pachetele ARM pe hardware nativ, montarea FUSE obișnuită și alte distribuții Linux. Fișierele Windows nu sunt semnate.

## Reproducerea testelor

Urmează [ghidul de compilare](BUILDING.md). Folosește comenzile pentru fiecare platformă numai după pregătirea pachetelor sale. Vezi [Linux](LINUX.md) pentru pornirea pe fiecare arhitectură și [Publicare](RELEASE.md) pentru sumele de control.

```powershell
./scripts/Test-All.ps1 -CaptureScreens
python scripts/benchmark.py
./scripts/Build-Python.ps1
./scripts/Test-Windows.ps1
./scripts/Test-Android.ps1 -BundleTool .work/bundletool.jar
```

[Capturile interfeței](../../screenshots/) folosesc date fictive. Raportează orice diferență cu versiunea, platforma, rezultatul așteptat și un exemplu minim fictiv.
