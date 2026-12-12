# Skill: Granskning (grind + fem röster)

**Syfte:** ge Johan ett ärligt underlag att själv säga ja eller nej till. Vi sätter **inga poäng**. Ett poängtal döljer varför en idé är bra eller dålig. Johan bedömer själv utifrån vad rösterna hittat, var de är oense och vad som är kontrollerat.

Granskningen har två delar:
1. **Grinden:** billig, för varje idé. Ja eller nej, inga poäng.
2. **Fem röster:** dyrare, bara för idéer som klarat grinden.

---

## Del 1. Grinden (varje idé)

Svara ja eller nej på varje rad. Ett enda nej betyder att idén inte går vidare. Skriv vilken rad som fällde den och vad som saknas.

1. **Fasta krav:** klarar idén alla fasta krav i Tesen/Personalhandbok?
2. **Köparröster:** minst tre riktiga köpare som klagar eller frågar med egna ord, från minst två olika ställen, med länk och datum (se *Idéjakt*, Krav på belägg).
3. **Betalningsbelägg:** minst ett hårt bevis på att folk betalar för något jämförbart (antal sålda, betalande användare, recensioner på en betald produkt), med pris, länk och datum.
4. **Säljbar kanal:** finns ett sätt att faktiskt ta betalt där köparna finns? Kontrollera plattformens regler. Exempel: Chrome Web Store kan inte ta betalt sedan 2021, så ett betalt tillägg kräver egen betalning (till exempel Gumroad-licens eller Stripe).

**Klarar idén grinden:** status `klar för granskning`. **Klarar den inte:** status `vilande`, med vad som saknas. En vilande idé kan tas upp igen när nya belägg finns.

---

## Del 2. Fem röster (bara idéer som klarat grinden)

Arbetssättet bygger på principerna i Stanfords forskningsmetod STORM: flera perspektiv som var för sig ställer egna frågor, svar som alltid bygger på källor, en karta över var perspektiven är oense, och en faktakoll mot originalkällan innan något skrivs.

### Steg 1. Idékort (du själv, kort)
Skriv idén på högst fem rader: produkten, köparen, originalprodukten vi vill slå, luckan, och de **siffror och påståenden** som idén vilar på. Det är listan som faktakollen ska pröva i steg 5.

### Steg 2. Fem röster, var för sig
Starta en medhjälpare per röst. De får **inte** se varandras svar i det här steget, så att de inte smittar varandra. Ge varje röst idékortet, sin roll och sina frågor nedan. Den ställer sina frågor, söker svar i källor och ställer följdfrågor (högst två rundor).

| Röst | Frågar | Letar i |
|---|---|---|
| **Köparen** | Vem är jag, vad irriterar mig, vad använder jag i dag, vad skulle få mig att betala och byta? | 1–3-stjärniga recensioner, forumtrådar, frågor där köpare skriver själva |
| **Skeptikern** | Varför misslyckas det här? Finns ett gratis eller inbyggt alternativ? Stämmer siffrorna i idékortet? | Konkurrenters sidor, plattformens regler, källorna i idékortet |
| **Ekonomen** | Hur många måste köpa för att täcka kostnaden? Vad kostar avgifter, AI och konton? Vad tar konkurrenterna betalt? | Prissidor, avgiftssidor, försäljningssiffror |
| **Byggaren** | Kan vi bygga den minsta säljbara versionen på några dagar och sedan driva den utan människor? Vad kan gå sönder? | Plattformens tekniska regler, dokumentation, liknande öppna projekt |
| **Konkurrenten** | Om jag ägde originalprodukten, hur lätt täpper jag till luckan? Vilka andra fyller den redan? | Ändringsloggar, uppdateringsdatum, alternativa produkter |

**Varje röst lämnar högst cirka 300 ord:**
- **Tre viktigaste fynden**, vart och ett märkt [Fakta] med länk, datum och ordagrant citat eller siffra, eller [Bedömning].
- **Min slutsats i en mening:** stöder, tveksam eller emot, och varför.
- **Det här skulle ändra mig:** en mening.
- **Vinkel som saknas:** något ingen av de fem rösterna täcker (till exempel plattformens regler, juridik, säsong).

### Steg 3. Rösterna läser varandra
Ge varje röst de andra fyras svar. Varje röst skriver **högst cirka 150 ord:** var den håller med, var den är oense och varför (med källa), och vad den inte tror på hos de andra. Inga nya långa sökningar, bara en kontroll om det behövs för att avgöra en oenighet.

### Steg 4. Motsägelsekarta (du själv)
Gör en tabell över de viktigaste påståendena (högst åtta):

| Påstående | Stöder | Invänder | Vad avgör det | Läge |
|---|---|---|---|---|
| "Köpare betalar för bättre backup" | Köparen, Ekonomen | Skeptikern (gratisalternativ finns) | Om köp sker i testet | Öppen |

**Läge** är *Avgjord* (källorna visar svaret) eller *Öppen* (bara ett test eller ny källa kan avgöra). Är en oenighet viktig och går att avgöra med en kort sökning, skicka en ny medhjälpare med just den frågan, en gång.

### Steg 5. Faktakoll mot originalet
Starta en **ny** medhjälpare som inte har hittat källorna själv. Den öppnar varje länk bakom varje siffra och citat i idékortet och i motsägelsekartan och märker:
- **Bekräftad:** källan säger exakt detta.
- **Avviker:** källan säger något annat (skriv vad den säger).
- **Gick inte att öppna:** blockerad eller borta.

En siffra som inte är **bekräftad** får inte användas som belägg. Faller då grinden, går idén tillbaka till `vilande` med skälet.

### Steg 6. Underlag till VD:n (inga poäng)
Skriv på enkel svenska, högst en sida:
1. **Idén** i två meningar.
2. **Vad rösterna säger:** en rad per röst, med stöder, tveksam eller emot.
3. **Motsägelsekartan**, med avgjorda och öppna frågor.
4. **Faktakollen:** hur många uppgifter som bekräftades av hur många, och vilka som inte höll.
5. **Vinkel som saknas** och om den spelar roll.
6. **Svagaste punkten:** den öppna frågan som fäller idén om svaret blir fel. Det är den testet ska pröva (se *Testdesign*).
7. **Din bedömning i ord:** föreslå, vänta (och vad som saknas) eller stryk, och varför. Inget poängtal.

Spara underlaget i idébanken. Status `granskad`. Lämna sedan idén till VD:n med testförslaget enligt *Testdesign*.

---

## Kostnad och regler för AI-budget
- **Medhjälparna gör all läsning** (de kör på en billig modell). Du gör bara det som kräver omdöme: idékortet, motsägelsekartan och bedömningen.
- **Ungefärlig kostnad per fullständig granskning:** 12–20 kr [Uppskattning, utifrån testkörningen AIV-59: tre medhjälpare och cirka 26 sidor kostade drygt 4 kr]. Grinden kostar nästan ingenting extra.
- **Tak:** högst två fullständiga granskningar per vecka. Fler kräver Johans ja via VD:n.
- **Ligger fler idéer i kö** än taket tillåter: lämna listan till VD:n. VD:n kan erbjuda Johan att köra granskningen i sin Claude-chatt i stället, vilket inte belastar studions AI-budget.

## Undvik
- Att räkna fram ett poängtal eller en summa. Beslutet är Johans, utifrån skälen.
- Att låta rösterna se varandra innan steg 3.
- Att använda en siffra som inte klarat faktakollen.
- Allmän kritik som passar alla idéer ("svårt att genomföra").
- Att räkna besökare, följare eller gilla-markeringar som efterfrågan.

## Exempel
Granskningen den 12 december 2026 av fem idéer från idébanken är förebilden (fem röster, motsägelser, faktakoll). Den visade bland annat att sju siffror i idébanken inte gick att bekräfta, och att Chrome Web Store inte kan ta betalt. Båda sakerna skulle ha gått förbi ett poängsystem.

---
*Bygger på principerna i STORM och Co-STORM från Stanford ([stanford-oval/storm](https://github.com/stanford-oval/storm), MIT; Shao m.fl., "Assisting in Writing Wikipedia-like Articles From Scratch with Large Language Models", NAACL 2024): perspektivstyrda frågor, svar med källor, karta över oenighet och kontroll mot källan. Ingen kod från STORM används. STORM bedömer inte om något säljer, därför ligger beläggkraven i grinden kvar.*
