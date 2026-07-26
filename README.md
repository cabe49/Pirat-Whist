# PiratWhist

SwiftUI-app til iOS og iPadOS til at føre regnskab i Pirat Whist.

## Funktioner

- SwiftData-persistens med `Game` som master og `Round` som detail.
- Cascade delete fra spil til runder via SwiftData-relationen.
- Redigerbare spillernavne pr. spil.
- TabView med spiloversigt, omgangsoversigt, registrering og statistik.
- Bladre-funktion mellem gemte spil fra runde- og registreringsfanerne.
- Sletning af vilkårlige spil og runder, hvor totalerne genberegnes.
- Pointpreview inden en runde godkendes.

## Scoring

Normale meldinger bruger disse felter: melder, makker, melding, makker lagt kort, klør/uden trumf, antal vip og antal stik.

Ved vundet normal melding beregner appen grundpoint som:

```text
(antal stik - 6) * (melding - 6)
```

Ved tabt normal melding beregner appen grundpoint som:

```text
2 * (antal stik - melding) * (melding - 6)
```

Den medsendte regeltekst skrev vundet normal melding som `(melding - antal stik) * (melding - 6)`. Det ville give nul eller negative point ved opfyldte meldinger, så appen bruger den positive fortolkning ovenfor.

`Antal vip` kan være 0-3, hvor 0 betyder ingen vip. Hvert vip fordobler pointene, og `Klør/uden trumf` fordobler også pointene.

## Åbn projektet

Åbn `PiratWhist.xcodeproj` i Xcode og kør target `PiratWhist` på en iPhone- eller iPad-simulator.
