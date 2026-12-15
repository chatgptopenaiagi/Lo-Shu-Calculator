# Windows x64

[Lo Shu Calculator](../../README.ro.md)　/　[English](../WINDOWS.md) · **Română** · [Deutsch](../de/WINDOWS.md)

## Compilare

Folosește Flutter 3.50.2, Visual Studio cu instrumentele de dezvoltare desktop C++, un SDK Windows și NSIS. Verifică `flutter doctor -v`. Din rădăcina proiectului, cu Docker disponibil, rulează

```powershell
./scripts/Build-Windows.ps1 -UseDocker
./scripts/Test-Windows.ps1
```

Executabilul se compilează pe Windows. Containerul folosește NSIS 3.09 pentru programul de instalare. Pentru NSIS local omite `-UseDocker` și indică, dacă e necesar, calea compilatorului cu `-Makensis`. Scriptul verifică arhiva PDFium descărcată, adaugă bibliotecile VC de distribuție și licențele și folosește aceleași fișiere pentru ambele pachete. [Informațiile despre licențe](../../THIRD_PARTY_NOTICES.md) indică sursele.

## Verificare

Testul implicit extrage programul de instalare fără înregistrare, dezarhivează versiunea portabilă și compară fișierele. Ambele aplicații trebuie să afișeze primul cadru și să termine `--self-test`. Pentru instalare și dezinstalare completă rulează `./scripts/Test-Windows.ps1 -TestRegistration` pe un cont de test curat. Se verifică înregistrarea pentru utilizator, comenzile rapide și păstrarea unui fișier suplimentar. Evită sistemele cu aplicația deja instalată. Nu este necesar accesul de administrator.

Fișierele 1.0.0 nu au semnătură Authenticode. Verifică SHA-256 înainte de utilizare. Testele au rulat pe Windows 11 x64. Windows 10 rămâne neverificat. [Instalare](INSTALLATION.md) · [Verificare](VERIFICATION.md)
