# PiratWhist backlog

## Nu / aktivt
- Gem vært på Game og foreslå næste vært automatisk ved afslutning.

## Snart
- Vælg næste vært til kalenderaftale
- brug Player.address som event.location
- kontaktimport fra adressebog
- forbedret kamp-/mailflow

## Senere / idébank
- værtsrotation
- “næste spil hos …”
- deling af kampresultat
- flere historiske statistikker


# PiratWhist – release punch list

## A. Kernespillet

* [x] Opret et nyt spil
* [x] Kontrollér at spillerne står rigtigt
* [x] Registrér 3–5 almindelige runder
* [x] Registrér mindst én specialmelding
* [x] Kontrollér at score preview passer før godkendelse
* [x] Kontrollér at totals opdateres korrekt efter hver runde
* [x] Kontrollér at nyeste runde vises øverst

---

## B. Redigering af runder

* [x] Vælg en eksisterende runde fra **Runder**
* [x] Kontrollér at felterne indlæses korrekt i formularen
* [x] Ret en runde og tryk **Opdater**
* [x] Kontrollér at totals genberegnes korrekt
* [x] Slet en runde
* [x] Kontrollér at totals genberegnes korrekt efter sletning
* [x] Kontrollér at knapperne **Opdater / Slet** kun vises ved redigering af eksisterende runde

---

## C. Validering i registrering

* [x] **Godkend** er inaktiv, når der mangler melder
* [-] **Godkend** er inaktiv, når en melding med makker mangler makker - dette er tilladt
* [x] Makker kan ikke ende som samme spiller som melder
* [x] Skift af melding justerer tricks / makkerlogik korrekt
* [x] Specialmeldinger opfører sig korrekt ift. tricks og scoring
* [x] Form resetter korrekt efter godkendt ny runde

---

## D. Kamprapport / afslut spil

* [x] Afslut et spil
* [x] Åbn **Kamprapport**
* [x] Kontrollér at stilling / vinder / runder ser rigtige ud
* [x] Kontrollér at runder i kamprapport vises i ønsket rækkefølge
* [x] Kontrollér at navigation fra statistik til kamprapport stadig virker
* [x] Kontrollér share/export-rapport visuelt
* [x] Kontrollér rapport med lange spillernavne
* [x] Kontrollér rapport ved negativ vinder-score / meget tæt spil
---

## E. Næste spil + kalenderflow

* [ ] Opret næste spil fra kamprapport
* [ ] Vælg vært
* [ ] Vælg dato og tidspunkt
* [ ] Kontrollér at lokation sættes fra vært og kan redigeres
* [ ] Gem kalender-event
* [ ] Kontrollér at nyt spil bliver oprettet
* [ ] Kontrollér at **nyt spil får dato fra kalender-eventets startdato**
* [ ] Kontrollér at du ender i det nye spil på fanen **Registrering**
* [ ] Annullér kalenderoprettelse og kontrollér at der **ikke** oprettes et nyt spil

---

## F. Statistik

### Valgt spil

* [ ] Kontrollér **Vinder**, **Podie** og **quick stats**
* [ ] Kontrollér at **Kamprapport**-linket virker fra statistik
* [ ] Kontrollér at højeste/laveste score i valgt spil ser korrekt ud

### Overblik / spillere / makkerpar / point / rekorder

* [ ] Kontrollér at alle sektioner loader uden fejl
* [ ] Kontrollér at leaderboard-ikoner vises korrekt
* [ ] Kontrollér at top-3 lister giver mening
* [ ] Kontrollér at rekorder viser de rigtige navne og værdier
* [ ] Kontrollér statistik ved **kun ét spil**
* [ ] Kontrollér statistik ved **meget få runder**
* [ ] Kontrollér statistik ved **ingen spil** / tom state

* [ ] Kontrollér statistik efter sletning af en runde
* [ ] Kontrollér statistik efter rettelse af en gammel runde
---

## G. Backup / restore

* [x] Opret backup
* [x] Kontrollér at success-besked og sti ser fornuftig ud
* [x] Lav en synlig ændring i data (nyt spil eller ændret runde)
* [x] Kør restore
* [x] Kontrollér at ændringen forsvinder igen
* [x] Luk appen helt og åbn igen
* [x] Kontrollér at restore stadig holder efter genstart
* [ ] Eksportér backup til Files/Share
* [ ] Importér backup fra Files
* [ ] Kontrollér backup-info før import
* [ ] Test “Erstat eksisterende data”
* [ ] Test “Flet med eksisterende data”
* [ ] Prøv at importere en ugyldig/ikke-PiratWhist JSON og kontrollér at databasen ikke slettes
---

## H. Navigation og UI-state

* [x] Skift mellem **Spil / Registrering / Runder / Statistik**
* [x] Kontrollér at valgt spil følger med de rigtige steder
* [x] Åbn og luk sheets uden at gemme
* [x] Kontrollér at der ikke opstår “mærkelige” halvtilstande efter luk/annullér
* [x] Kontrollér at nyt spil og valgt runde nulstilles som forventet i flowene

---

## I. Tekst og polish

* [ ] Gennemlæs labels og knaptekster
* [ ] Kontrollér at success/error-alerts er forståelige
* [ ] Kontrollér at danske betegnelser er konsistente
* [ ] Kig efter visuelle ting: spacing, overskrifter, knapbredder, rækkefølger
* [ ] Kontrollér tomme states på alle faner
* [ ] Kontrollér destructive dialogs: slet runde, slet spil, restore
* [ ] Test på fysisk iPhone hvis muligt
---

# Min anbefalede test-rækkefølge i morgen

Hvis du vil gøre det effektivt, så tag dem i denne rækkefølge:

1. **A + B + C** → kernespil og runder
2. **D + E** → afslut spil + næste spil
3. **F** → statistik
4. **G** → backup/restore
5. **H + I** → sidste polishrunde

Så får du først bekræftet, at selve spilflowet er solidt, og bagefter alt det omkringliggende.

Og ja… jeg forstår dig godt 😄
Det er også den fase, hvor det bliver sjovt, fordi appen ikke længere bare er “kode”, men noget der **har fået personlighed og rytme**. PiratWhist er begyndt at ligne den slags app, hvor man får lyst til lige at åbne den igen for at se, om den stadig spiller lige så godt som i går.
