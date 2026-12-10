# Drawing review gate – v0.8.0

## Scop

`DrawingReview` este un filtru determinist între extracția AI a unui desen de strunjire și etapa CAM. Nu este OCR, CAD kernel, simulator sau verificare de siguranță a mașinii.

## Comportament

- Nu completează cote lipsă și nu deduce semifabricatul.
- Blochează continuarea spre CAM când lipsesc diametrul brutului, lungimea sau profilul exterior minim.
- Blochează puncte cu valori nefinite, diametre nepozitive, Z pozitiv, ordine Z invalidă, scăderi de diametru în profilul exterior ori depășirea brutului/lungimii.
- Aplică verificări structurale de bază ale profilului de alezaj și avertizează că grosimea peretelui trebuie verificată geometric.
- Păstrează cotele necitite ca avertismente; nu le estimează.
- `canProceedToCam == true` înseamnă doar că acest set limitat de verificări structurale nu a găsit blocaje. Nu înseamnă că desenul este interpretat corect sau că programul NC este sigur.

## Limitări

- Domeniu: profil simplificat de strunjire, în mm, cu Z negativ spre bacuri.
- Nu validează toleranțe, rugozități, raze, canale, degajări, contrapante, conuri de găurire, prinderi, scule, compensări, cinematică sau coliziuni.
- Nu înlocuiește comparația cu desenul original și aprobarea operatorului.
