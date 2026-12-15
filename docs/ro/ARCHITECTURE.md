# Arhitectură

[Lo Shu Calculator](../../README.ro.md)　/　[English](../ARCHITECTURE.md) · **Română** · [Deutsch](../de/ARCHITECTURE.md)

## Două implementări

Flutter oferă aceeași interfață adaptivă pe Windows, Android și Linux. Aplicația citește resurse locale și deleagă sistemului dialogurile pentru fișiere și tipărire. Un serviciu Python ar adăuga un interpretor fiecărei instalări. O singură bibliotecă de calcul ar reduce independența verificării încrucișate. Pachetul Python rulează separat, fără interfață grafică obligatorie. Calculatorul nu conține server local, bază de date, client de rețea sau interpretor integrat.

## Circulația datelor

1. `app/lib/widgets/date_form.dart` preia data civilă. `mathematics/annual.dart` validează data gregoriană, stabilește anul ajustat și explică ambele metode, prin rest și prin cifre. Data sistemului servește la marcarea viitorului. `Year` folosește text zecimal cu semn pentru deplasări arbitrare, adunare și generare la cerere.
2. `core/catalog.dart` citește catalogul local `shared/lo_shu_data/` prin pachetul Flutter. Python citește aceleași fișiere JSON cu `importlib.resources`. Schimbarea limbii reformatează rezultatul existent. `core/session.dart` păstrează datele sesiunii în memorie.
3. `mathematics/square.dart` furnizează geometria și relațiile dintre membrii grupului. Transformările păstrează asocierile originale.
4. `reports/` generează documentele, inclusiv structura DOCX și fonturile PDF încorporate. `services/files.dart` folosește un selector de fișiere pe calculator și un canal nativ pe Android. Furnizorul Android acceptă doar adresa URI a PDF-ului curent, pentru citire. Serviciul de tipărire gestionează previzualizarea.
5. Interfața de comandă și API-ul Python implementează calculul în `python/src/lo_shu_calculator/`. Testele folosesc aceiași [vectori](../../shared/test-vectors/) și aceleași [scheme](../../shared/schemas/).

## Extindere

Pentru o limbă nouă, adaugă catalogul, înregistrarea în listele de limbi, textele pentru terminal, câmpurile profilurilor, exemple de export și teste pe ecrane înguste. Păstrează identificatorii JSON stabili. Tratează modificările datelor serializate ca modificări ale API-ului. Compară fiecare formulă nouă cu o referință independentă și [verific-o](VERIFICATION.md) înainte de a schimba rezultatele așteptate. Separă interpretarea culturală de dovezile matematice.
