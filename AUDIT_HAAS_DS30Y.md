# Audit de compatibilitate – arhiva Haas DS-30Y

Data auditului: 14 noiembrie 2026  
Scop: inventarierea sintaxei și a funcțiilor întâlnite în fișierele furnizate, fără modificarea programelor originale.

## 1. Calitatea fișierelor

În arhivă există 13 fișiere cu extensia `.NC`/`.nc`:

- 11 sunt fișiere text NC care pot fi inspectate ca programe;
- `O25466.nc` și `O25467.nc` încep cu semnătura ZIP/OOXML (`PK`), deci sunt documente Microsoft Word redenumite cu extensia `.nc`, nu fișiere NC text. Nu trebuie trimise validatorului ca programe G-code până când nu se extrage și verifică textul real.
- `O25460.nc` conține antetul intern `O25462`, nu `O25460`. Este o neconcordanță nume fișier / număr program care trebuie clarificată înainte de transferul pe control.
- `O20300.NC`, `ON28050.NC` și `ON28051.NC` folosesc antete cu numele fișierului între paranteze unghiulare, nu un bloc simplu `O####`. Validatorul generic poate raporta lipsa numărului de program; acest lucru nu dovedește singur că fișierul este invalid pentru metoda de transfer folosită.
- `FIN INSIDE 0.3 ANGLE.NC` folosește `O0000`; trebuie verificat dacă este număr de program intenționat sau placeholder.

Cele 11 fișiere text însumează aproximativ 16.623 de linii NC.

## 2. Funcții observate în codul executabil

| Funcție | Dovezi în arhivă | Consecință pentru aplicație |
|---|---|---|
| G53 | retrageri în coordonate mașină, inclusiv blocuri `G53 X0.` după un bloc G00 | validatorul trebuie să urmărească modul de mișcare anterior și să nu emită avertisment fals doar pentru lipsa G00 în același bloc |
| G76 | 8 blocuri în 4 programe text | implementarea trebuie să recunoască forma Haas într-un singur bloc, cu X, Z, K, D, A, P și F în exemplele existente |
| G243 | 7 apariții în 4 programe | ciclu de găurire axial/radial cu scula antrenată; nu este acoperit de generatorul actual |
| G199 / G198 | sincronizare arbore principal/secundar în 3 programe | necesită reguli dedicate de sincronizare și verificare a transferului piesei |
| G14 / G15 | selectare mod arbore secundar în programele transferului | trebuie modelate explicit înainte de generarea automată a programelor cu subarbore |
| B | deplasări în coordonate mașină în secvențe de transfer | nu trebuie tratate ca o axă liniară obișnuită fără verificarea cinematicii și limitelor mașinii |
| M133 / M135 | pornire/oprire sculă antrenată în programele de găurire | codurile M trebuie mapate la configurația efectivă a mașinii |
| M45 / M46 / M68 / M204 / M205 | secvențe în O20300 | coduri dependente de configurația mașinii; nu se deduce funcția lor numai din numărul M |

Nu a fost găsit un bloc G83 executabil în fișierele text curate; aparițiile textului în alte zone trebuie tratate ca posibil comentariu sau documentație, nu ca dovadă de ciclu activ.

## 3. Modificări în versiunea 0.3.3

- Eliminarea comentariilor suportă comentarii între paranteze și comentarii de linie `;`.
- Parantezele neechilibrate sunt raportate.
- Validatorul urmărește modul modal G00/G01/G02/G03 și nu mai marchează automat ca suspect blocul `G53 X0.` dacă există un mod de mișcare anterior.
- Blocurile `G53 G01 B...` sunt recunoscute ca mișcare liniară explicită.
- G76 verifică parametrii X, Z, K, D și F, precum și valori pozitive pentru K și D. Aceasta este o verificare de bază, nu o validare completă a filetului.
- Au fost adăugate teste cu fragmente reprezentative extrase din programele furnizate: G53, G76, G243, G199/G198 și mișcări pe B.

## 4. Limite și riscuri rămase

Acest audit nu stabilește dacă programele sunt sigure pentru rulare. Nu au fost verificate:

- limitele reale ale axelor X/Z/Y/C/B și pozițiile de referință;
- geometria portsculelor, sculelor antrenate, bacurilor și piesei;
- coliziunile, sincronizarea arborilor și condițiile reale de transfer;
- semnificația tuturor codurilor M specifice configurației DS-30Y;
- opțiunile instalate pe controler și parametrii/setările mașinii;
- semantica completă și parametrii G76/G243 în versiunea exactă de control;
- rezultatele unei simulări Haas Graphics sau ale unui simulator CAM cu modelul cinematic corect.

Nu s-au modificat fișierele NC originale. Nu s-a executat `flutter analyze`, `flutter test` sau build, deoarece Flutter și Dart SDK nu sunt instalate în mediul curent.

## 5. Următorii pași recomandați

1. Obține manualul Haas și lista de opțiuni/configurație pentru controlerul DS-30Y exact.
2. Clarifică neconcordanța O25460/O25462 și documentele Word cu extensie `.nc`.
3. Creează un profil de mașină cu limite și opțiuni confirmate, fără valori presupuse.
4. Adaugă un parser modal cu stări separate pentru arbore principal/secundar, scule antrenate, planuri, moduri de avans și cicluri.
5. Validează fiecare funcție nouă cu fragmente NC cunoscute și cu simulare independentă înainte de a permite exportul ca program recomandat.
