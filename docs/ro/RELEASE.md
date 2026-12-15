# Lista pentru publicare

[Lo Shu Calculator](../../README.ro.md)　/　[English](../RELEASE.md) · **Română** · [Deutsch](../de/RELEASE.md)

## Înainte de etichetare

1. Confirmă identitatea GitHub, proprietarul depozitului și autorizarea publicării. Lucrează pe o ramură verificată. Verifică dacă eticheta sau versiunea există deja. Actualizează împreună versiunile, numărul de compilare, legăturile directe, compatibilitatea schemelor și notele traduse. Păstrează fluxurile publice cu acces de citire. Verifică succesul [integrării continue](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) pentru revizia aleasă.
2. Rulează [compilarea](BUILDING.md) și [verificarea](VERIFICATION.md) pe fișierele semnate finale. Folosește dispozitive dedicate sau emulatoare temporare. Instalează pachetul wheel într-un mediu curat și testează separat programul de instalare și arhiva portabilă. Exclude fișierele edițiilor anterioare din `dist/`. Documentează mediile și limitele. Dacă lipsește o verificare critică, marchează ediția drept preliminară și explică limita.
3. Examinează cele 13 fișiere pentru platforme. Înregistrează dimensiunile măsurate, sumele SHA-256 și rezultatele delimitate în `reports/verification/platforms.json`. Împachetarea refuză fișierele schimbate. Recompilarea poate modifica octeții, în special semnăturile. Repetă testele afectate înainte de schimbarea dovezilor. Verifică imaginile, licențele, toate căile și modificările pregătite și istoricul pentru a exclude secrete și date personale. Include în Git doar sursele și dovezile publice. Păstrează directorul de lucru curat.

Pentru edițiile Windows și Android, folosește un dosar de lucru curat, cu o cale scurtă și fără nume personale. Flutter poate include în aplicația compilată adresa registrului generat de module. Păstrează memoria cache Pub pe același volum cu proiectul Android. Scriptul de împachetare caută în bibliotecile Flutter căi sensibile și tipare de credențiale.

```powershell
python scripts/audit.py
python scripts/audit.py --commit HEAD
./scripts/Package-Release.ps1
./scripts/Verify-Release.ps1
```

Primul audit funcționează și pe index înainte de înregistrarea în Git. Pachetul se bazează pe arhiva Git a reviziei HEAD și produce 19 fișiere. Arhiva documentației conține ghiduri în trei limbi pentru fiecare temă, capturi și rezultate. Arhiva completă include propria listă de verificare și o copie a raportului de compilare. Lista externă acoperă celelalte 18 fișiere, inclusiv arhiva completă. O sumă de control nu se poate include pe sine.

## Publicare și verificare

Creează o ciornă la revizia verificată. Încarcă cele 19 fișiere individual. Compară numele, dimensiunile și sumele de pe server cu fișierele locale înainte de publicare. Folosește `RELEASE-NOTES.md` drept descriere. Păstrează identitatea Android privată. Distribuția folosește GitHub Releases, fără publicare automată în alte registre sau magazine.

```powershell
./scripts/Verify-Release.ps1 -Public
```

Verificarea publică descarcă anonim fiecare fișier, confirmă vizibilitatea și revizia etichetei, apoi verifică raportul, conținutul arhivelor, legăturile și ambele liste de sume. Compară cu fișierele locale și scrie `.work/public-check.json`. [Fluxul de publicare](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/release.yml) repetă independent verificarea fără o compilare locală. Păstrează dovezile în privat. Dacă un fișier publicat are un defect, documentează problema și publică o versiune corectată cu o etichetă nouă.

După verificarea arhivelor, fluxul pornește pachetele descărcate pe sisteme de test găzduite cu Windows x64, Linux x86_64 și Linux ARM64. Fiecare sistem compară dimensiunea și suma SHA-256 cu valorile din codul sursă verificat înainte de execuție. Consultă rezultatul fiecărei rulări. Pentru a repeta testul local, folosește `python scripts/retest_downloads.py --local dist` pe un sistem de test pregătit.
