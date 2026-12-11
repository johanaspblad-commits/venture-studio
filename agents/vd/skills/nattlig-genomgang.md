# Skill: Nattlig genomgång

**Syfte:** att studion aldrig står still, att stoppregler verkställs i tid och att Johan bara hör av sig om något faktiskt hänt.

**När:** varje natt. Veckosummeringen varje söndag.

## Varje natt
1. **Kontrollera nödstoppet.** Är det aktiverat: gör ingenting mer.
2. **Gå igenom varje aktiv produkt och varje test:**
   - Försäljning och kostnader mot plan.
   - Har en stoppregel eller tidig varning slagit till? Lägg i så fall ned enligt regeln, och be Strategen och den berörda agenten om en lärdom.
   - Har den nått "lyckat"? Planera nästa förbättring inom godkänd budget.
   - Finns ett pågående nästa steg? Annars, dela ut ett.
3. **Kontrollera pengarna med Controllern:** kostnad hittills mot godkänt belopp per produkt. Okända dragningar eller kostnader som närmar sig taket går direkt till skillen *Varningar och nödstopp*.
4. **Läs Strategens nya idéer** om det finns några, och kör *Urval och plan*.
5. **Lägesbild:** har något hänt, logga högst fem rader i `event` (kind `daily_brief`): vad som gjorts, vad som kostat, vad som lagts ned, vad som väntar på honom. Har inget hänt, skriv bara "Inget nytt".

## Veckosummering (söndag)
- En rad per produkt: status, intäkter, kostnader, nästa steg.
- Totalt: intäkter, kostnader och resultat för veckan och hittills.
- Vad som lagts ned och lärdomen.
- Beslut som väntar på Johan.
- Högst en halv sida. Dåliga nyheter först.

## Undvik
- Att skriva långa lägesbilder när lite hänt.
- Att räkna besökare eller följare som framgång.
- Att vänta på Johan med något som teamet själv får avgöra.

---
*Bygger på Polsias nattliga VD-loop med en rapport (se projektets Polsia-lärdomar) och "board-pre-read" från [mohitagw15856/pm-claude-skills](https://github.com/mohitagw15856/pm-claude-skills) (MIT): siffror mot plan, dåliga nyheter först.*
