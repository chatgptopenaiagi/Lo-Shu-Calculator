# Instalarea versiunii 1.0.0

[Lo Shu Calculator](../../README.ro.md)　/　[English](../INSTALLATION.md) · **Română** · [Deutsch](../de/INSTALLATION.md)

Alege o variantă de pe [pagina versiunii](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/tag/v1.0.0) sau începe cu `README-FIRST.txt` din pachetul complet. Poți copia fișierele pe un dispozitiv fără internet. Compară amprenta SHA-256 cu linia potrivită din `SHA256SUMS.txt`. Oprește-te dacă diferă. Egalitatea verifică integritatea fișierului. Confirmă separat proprietarul proiectului.

```powershell
Get-FileHash .\Lo-Shu-Calculator-1.0.0-Windows-x64.exe -Algorithm SHA256
```

## Windows x64

Rulează `Lo-Shu-Calculator-1.0.0-Windows-x64.exe` pentru instalare în contul curent. Alege un dosar gol. Înainte de reinstalare folosește secțiunea Aplicații instalate pentru dezinstalare. Programul de instalare și aplicația nu sunt semnate digital. Windows poate avertiza că editorul este necunoscut. Respectă regulile locale de securitate. Am verificat Windows 11 x64. Windows 10 x64 necesită încă un test.

Pentru varianta portabilă extrage **tot** conținutul arhivei `Lo-Shu-Calculator-1.0.0-Windows-Portable.zip` într-un dosar nou. Deschide `lo_shu_calculator.exe` lângă bibliotecile DLL și dosarele `data` și `Licenses`. Mută dosarul doar în întregime. Salvează rapoartele separat. Nu ai nevoie de drepturi de administrator, Python sau Flutter.

## Android

Cea mai simplă alegere este `Lo-Shu-Calculator-1.0.0-Android.apk`. Pentru un dispozitiv ARM64 verificat poți folosi varianta mai mică `Android-arm64-v8a.apk`. Există și APK-uri pentru ARMv7 și x86_64. Instalează o singură variantă. Versiunea minimă declarată este Android 7.0 (API 24). Nu s-a testat pe un Vivo V50 Lite 5G fizic. Fișierul AAB este destinat instrumentelor de distribuire și nu se instalează direct.

Deschide APK-ul din managerul de fișiere. Verifică mesajul sistemului și permisiunea de instalare pentru sursa respectivă. Actualizările trebuie să păstreze aceeași identitate de semnare. Dacă Android semnalează o semnătură incompatibilă, oprește-te și verifică originea fișierului. Nu dezinstala aplicația existentă pentru a ocoli această verificare. Cu Android Build Tools poți folosi `apksigner verify --verbose --print-certs FILE.apk`.

Amprenta SHA-256 a certificatului · `cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617`

## Linux

Flutter încarcă `libGLESv2.so.2` în timpul execuției. Biblioteca poate lipsi chiar dacă sistemul are OpenGL pentru desktop. Instalează `libgles2` înainte de a porni aplicația dacă biblioteca lipsește. Pachetul DEB din v1.0.0 nu o declară printre dependențe. Pe Ubuntu 24.04 cu o sesiune grafică funcțională, comanda următoare instalează bibliotecile folosite la testare.

```sh
sudo apt install libgtk-3-0t64 libegl1 libgl1 libgles2 libgl1-mesa-dri
```

Pachetele vizează Ubuntu 24.04 cu GTK 3, glibc 2.39 sau o versiune compatibilă, o sesiune grafică și OpenGL funcțional. AppImage x86_64 poate folosi FUSE. Dacă nu este disponibil, rulează `APPIMAGE_EXTRACT_AND_RUN=1 ./Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage`. Această a doua metodă a fost testată.

```sh
sha256sum Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
chmod +x Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
./Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
```

Pentru varianta dezarhivată păstrează dosarul intact. Pe Linux ARM pe 64 de biți înlocuiește `x86_64` cu `arm64`.

```sh
tar -xzf Lo-Shu-Calculator-1.0.0-Linux-x86_64.tar.gz
./Lo-Shu-Calculator-1.0.0-Linux-x86_64/AppRun
```

Pe un sistem x64 compatibil din familia Debian poți instala pachetul cu `sudo apt install libgles2 ./lo-shu-calculator_1.0.0_amd64.deb`. Instalarea la nivelul sistemului necesită drepturi de administrator. Pregătește dependențele înainte de deconectare. Pornește `lo-shu-calculator` din meniu sau terminal. Pentru dezinstalare folosește `sudo apt remove lo-shu-calculator`.

## Python

Folosește Python 3.10 sau o versiune ulterioară într-un mediu virtual. Rulează comenzile în dosarul pachetului wheel. Dacă lansatorul lipsește din PATH, urmează `python -m lo_shu_calculator` cu aceleași argumente.

```sh
python -m pip install --no-index --no-deps lo_shu_calculator-1.0.0-py3-none-any.whl
lo-shu verify
lo-shu calculate --date 1990-06-15
```

[Ghid de utilizare](USER-GUIDE.md) · [Verificare](VERIFICATION.md) · [Compilare din surse](BUILDING.md)
