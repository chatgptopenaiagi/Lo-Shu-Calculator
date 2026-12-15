# Pachete Linux

[Lo Shu Calculator](../../README.ro.md)　/　[English](../LINUX.md) · **Română** · [Deutsch](../de/LINUX.md)

Motorul Flutter încarcă dinamic OpenGL ES. Aplicația se poate opri chiar dacă `ldd` găsește toate bibliotecile legate direct. Arhiva v1.0.0 necesită aceleași biblioteci grafice ca versiunile ulterioare. [Ghidul de instalare](INSTALLATION.md) include comanda pentru Ubuntu. Testele automate verifică lista de dependențe a pachetelor Debian nou create și încarcă biblioteca pe sistemele care testează fișierele descărcate.

## Două variante de compilare

Rulează comenzile PowerShell pe o gazdă Docker care poate executa arhitectura aleasă. Imaginea proiectului pornește de la Ubuntu 24.04, instalează instrumentele și verifică revizia Flutter din Git. Alternativ, rulează comenzile Bash direct pe arhitectura țintă, într-un mediu Linux pregătit. [Rețeta containerului](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/scripts/linux.Dockerfile) indică pachetele necesare.

```powershell
./scripts/Build-Linux.ps1 -Architecture amd64
./scripts/Build-Linux.ps1 -Architecture arm64
```

```sh
bash scripts/Build-Linux.sh dist
bash scripts/Test-Linux.sh dist "$PWD/.work/screen"
```

Scriptul copiază într-un dosar temporar doar fișierele necesare, compilează Flutter pentru procesorul gazdă, verifică suma PDFium și colectează bibliotecile. Pornește fiecare arhivă extrasă cu `AppRun` pentru a include bibliotecile locale și pictograma în căile de căutare. Pe x86_64 se generează și un pachet Debian și un AppImage de tip 2. GTK 3, glibc și suportul grafic provin din sistem.

## Verificarea componentelor și teste

Componenta de pornire folosește o etichetă externă variabilă și o sumă SHA-256 fixă. Dacă fișierul extern se schimbă, folosește o copie arhivată și verificată a `runtime-x86_64` și a celorlalte componente din `LO_SHU_INPUTS` sau indică `-Inputs` în PowerShell. Folosește numele și sumele din [script](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/scripts/Build-Linux.sh). Nu omite verificarea. AppImage include sursele și licențele aferente în `Licenses/AppImage`.

`Test-Linux.sh` folosește Xvfb, OpenGL software, un test al primului cadru și o lansare obișnuită. Scriptul PowerShell execută testele fără rețea și instalează fișierul DEB într-un container temporar, fără modificarea gazdei. În afara containerului, testul extrage fișierul DEB. Testul AppImage folosește `APPIMAGE_EXTRACT_AND_RUN=1`. Pentru capturi pe Linux indică un dosar de ieșire prin cale absolută. [Instalare](INSTALLATION.md) · [Verificare](VERIFICATION.md)
