# DartAi CAD/CAM v2.8.0 — Android Only

**Etapa:** configurarea exactă a utilajului și calificarea postprocesorului.

### Noutăți
- Profil individual pentru fiecare utilaj: producător, model, variantă, controler și versiune.
- Declararea axelor, limitelor, opțiunilor, sculelor și codurilor M.
- Documentație OEM și dovezi de validare asociate profilului.
- Verificator offline: `python3 scripts/validate_machine_profile_v2_8.py`.
- Teste: `python3 scripts/test_machine_profile_v2_8.py`.

### Regula de siguranță
Catalogul universal nu înseamnă postprocesor universal. Exportul NC de producție rămâne blocat până la calificarea postului pentru utilajul exact și confirmarea operatorului. Nu există fallback G-code generic.

### Limite
Validarea automată verifică structura și existența referințelor, nu certifică mașina. Profilele exemplu sunt demonstrative și nu trebuie folosite pentru generare NC fără date reale și verificare OEM/operator.
