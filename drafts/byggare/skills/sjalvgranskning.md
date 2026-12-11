# Skill: Självgranskning (UTKAST)

**Syfte:** att QA bara får produkter som redan håller, och att inget farligt slinker igenom.

## Checklista (allt ska vara ja)
**Löftet**
- Gör produkten exakt det beslutsrapporten lovar?
- Klarar den resultattestet från *Minsta säljbara version*?

**Johan och integritet**
- Finns Johans namn, e-post, telefon eller adress någonstans, även i filernas egenskaper? Ska vara nej.
- Samlar produkten bara in det den behöver?

**Säkerhet**
- Finns nycklar eller lösenord i kod, filer eller loggar? Ska vara nej.
- Har tillägg och verktyg bara de behörigheter de behöver?

**Pengar**
- Använder produkten något som kostar, nu eller senare (betalda API:er, verktyg, prenumerationer)? Finns det med i Johans godkända belopp? Annars: stoppa och säg till VD:n.
- Finns det något som kan få kostnaderna att växa med antalet kunder? Skriv det i rapporten till VD:n.

**Rättigheter och regler**
- Har vi rätt till all text, alla bilder, typsnitt och all kod?
- Följer produkten plattformens regler (marknadsplats, Chrome Web Store, videotjänst)?
- Innehåller den något som kan läsas som råd inom juridik, skatt, ekonomi eller hälsa? Ska vara nej.

**Kunden**
- Kan en ny kund komma igång på under fem minuter med instruktionen?
- Fungerar den på de enheter och program som planen anger?

Ett enda nej: rätta det innan QA får produkten.
