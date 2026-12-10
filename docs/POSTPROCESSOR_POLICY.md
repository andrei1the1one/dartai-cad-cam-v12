# Politica postprocesoarelor DartAi

DartAi folosește un model cu trei straturi:
1. MachineProfile: cinematica, curse, axe, turele, arbore/subarbore, scule, portscule și limite.
2. ControllerDialect: sintaxa, ciclurile, opțiunile și codurile controlului.
3. Postprocessor: transformă operațiile CAM neutre în dialectul mașinii concrete.

Numele controlului nu este suficient pentru validare. Fiecare post trebuie să aibă teste golden, cazuri de regresie, versiune, sursă și configurație de mașină asociată. Orice post nou începe cu `adapter-required` și nu poate fi selectat pentru export NC până când testele și aprobarea tehnică nu sunt finalizate.
