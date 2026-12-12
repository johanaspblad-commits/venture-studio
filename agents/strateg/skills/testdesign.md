# Skill: Testdesign

**Syfte:** ge varje idé ett eget, billigt test som ger ett tydligt ja eller nej inom 30 dagar, genom att faktiskt sälja.

## Grundregler
- **Testa den svagaste punkten.** Testet riktas mot den öppna frågan som *Granskning* pekade ut som svagaste punkten. Testa inte det som redan är säkert.
- **Produkten är testet.** Bygg den minsta version som går att sälja på riktigt, och mät verkliga köp. Intresseanmälningar, klick och gilla-markeringar räknas inte som bevis.
- **Inget standardtest.** Väntelista, annons eller smakprov används bara om det är just det som bäst prövar den här idéns svaga punkt. Motivera valet i en mening.
- **Siffrorna sätts i förväg** och ändras inte under testet.

## Steg
1. **Svagaste punkten:** skriv den i en mening (från *Granskning*, steg 6).
2. **Minsta säljbara version:** vad exakt läggs ut? Hur lång tid tar det för Byggaren? (Mål: högst några dagar.)
3. **Plats och kanal:** var säljs den, och hur hittar köparna den? Välj efter var just de här köparna redan letar.
4. **Pris:** utgå från vad konkurrenterna tar och vad kunderna betalar i dag. Skriv varför.
5. **Testtid:** normalt 30 dagar, kortare om möjligt.
6. **Föreslaget budgettak:** allt inräknat (AI, annonser, avgifter), uppdelat per post. Det är ett förslag: Johan godkänner beloppet i beslutsrapporten, och ingen krona spenderas innan dess.
7. **Kostnadsvarning:** allt i testet som kan driva kostnader, med värsta fall i kronor (annonser med klickpris, prenumerationer som förnyas automatiskt, avgifter per försäljning). Finns inget sådant: "inga rörliga kostnader".
8. **Lyckat:** en siffra för sålda exemplar (eller intäkt) som betyder "fortsätt och förbättra".
9. **Stopp:** en siffra som betyder "lägg ned". Mellan stopp och lyckat: en enda justering inom godkänd budget, sedan nytt beslut.
10. **Tidig varning:** en kontroll halvvägs, till exempel "noll köp efter 15 dagar trots X besök", som gör att testet avbryts tidigt och sparar pengar.
11. **Det här behöver Johan starta:** vilka konton och kort som krävs (till exempel säljkonto på en marknadsplats, Chrome Web Store-utvecklarkonto, Stripe), ungefär hur lång tid det tar, och vad som redan finns. Står det "inget nytt" är allt på plats.

## Exempel på hur testet skiljer sig mellan idéer
- *Mall där osäkerheten är om folk betalar alls:* lägg ut den direkt på en marknadsplats där köparna redan söker, med ett gratis smakprov. Mät köp.
- *Guide där osäkerheten är om folk hittar den:* publicera ett gratis kapitel som en sökoptimerad sida på studions egen webb, med köpknapp till hela guiden. Mät besök från sök och köp.
- *Tillägg där osäkerheten är om folk byter från ett gammalt tillägg:* släpp en gratisversion som löser huvudproblemet och en betald funktion. Mät installationer och uppgraderingar.

Exemplen visar tänket, inte mallar att kopiera.

## Siffror för lyckat och stopp
Utgå från det föreslagna budgettaket: testet ska som minst visa en väg till att tjäna tillbaka sin kostnad. Exempel: budgettak 400 kr och pris 149 kr ger att runt 3 sålda täcker kostnaden. Stopp sätts nära den nivån, lyckat klart över. Skriv uträkningen.

## Undvik
- Att föreslå månader av byggande som test.
- Att mäta något annat än köp när köp går att mäta.
- Tester som kräver Johan, hans namn eller hans privata konton.
- Att flytta målen när testet går dåligt.

---
*Bygger på "The next experiment" i "startup-idea-validator" och "Cheap validation experiments" i "business-idea-validator" från [mohitagw15856/pm-claude-skills](https://github.com/mohitagw15856/pm-claude-skills) (MIT), samt principen "set thresholds and stop rules before running experiments" från vasilyu1983/startup-idea-validation. Anpassat till studions regel att testa genom verklig försäljning.*
