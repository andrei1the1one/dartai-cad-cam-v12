# Postprocessor Qualification Gate — 2.3.0

## Model de maturitate

1. `catalogOnly`: doar descoperire; fără preview NC.
2. `adapterRequired`: nu există emitter; fără preview NC.
3. `integratedTested`: emitter compilabil și fixture tests trecute; preview permis.
4. `sourceDerivedUnverified`: emitter provenit din surse/exemple; preview permis, NC neeliberabil.
5. `machineVerified`: configurația fizică exactă a trecut dovezile obligatorii; NC poate fi eliberat numai după toate verificările.

## Identitatea mașinii
Fingerprint-ul SHA-256 include machine ID, controller ID, versiunea controlerului, tehnologia, setul de axe și opțiunile instalate. Listele sunt sortate înainte de serializarea canonică. Orice schimbare invalidează fingerprint-ul.

## Dovezi obligatorii pentru eliberarea NC
- URL/sursă și identificator de licență;
- versiune exactă de postprocesor;
- set de fixture/golden tests trecut;
- fingerprint identic cu profilul activ;
- program NC de referință revizuit pentru mașina exactă;
- simulare verificată;
- aprobare tehnologică/operator responsabil;
- nivel `machineVerified`.

## Integrare
`PostprocessorQualification.evaluate(...)` este un serviciu pur Dart. Orice ecran sau serviciu de export trebuie să verifice `canReleaseNc` înainte de a scrie un fișier NC sau a-l transfera către utilaj. Preview-ul nu este fișier executabil de producție.
