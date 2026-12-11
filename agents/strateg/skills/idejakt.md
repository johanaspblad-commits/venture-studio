# Skill: Idéjakt

**Syfte:** hitta problem som folk redan vill betala för att få lösta, inom en aktiv kategori, och spara dem med belägg.

**När:** varje dag, en kategori i tur och ordning, så att alla sju hinns med varje vecka. Fördela månadens AI-budget över de sju kategorierna. Räcker den inte, prioritera kategorierna med starkast signaler senaste månaden och säg till VD:n.

## Steg
1. **Läs först** lärdomsbanken och idébanken. Notera vad som redan prövats, strukits eller sålt bra.
2. **Välj källor själv** från källkartan nedan. Byt minst en källa varje vecka så att du inte fastnar i samma hörn. Du får lägga till nya källor om du motiverar dem.
3. **Sök i rundor** (5–8 sökningar per kategori):
   - Runda 1, brett: vad klagar folk på, vad efterfrågas, vad säljer?
   - Runda 2, på djupet: följ upp de två eller tre mest lovande spåren.
   - Runda 3, korskontroll: hitta minst två oberoende källor för samma problem.
   - Runda 4, verklighetskoll: varför finns det inte redan en bra lösning? Finns den, är den dålig, dyr, engelsk eller övergiven?
4. **Spara** varje lovande idé i idébanken (fält nedan). Spara även strukna idéer med skälet.
5. **Poängsätt** enligt skillen *Poängsättning*.

## Källkarta
Exempel, inte en fast lista. Välj det som passar veckans spår.

**Alla kategorier**
- Forum och grupper där målgruppen pratar: Reddit, Facebookgrupper (öppna), branschforum, Flashback, Quora. Leta efter "finns det någon mall/app/guide för…", "hur gör ni med…", "jag hatar att…".
- Googles automatiska förslag och "Andra frågar också" för problemord.
- Google Trends för riktning (växer, stabil, minskar) och säsong.
- Produkt- och lanseringssajter: Product Hunt, Indie Hackers (folk som delar intäkter).

**Mallar**
- Etsy och Gumroad: sök "template", "spreadsheet", "planner". Titta på antal recensioner (ungefärligt mått på försäljning), pris, och 1–3-stjärniga recensioner (vad saknas?).
- Notions och Canvas mallgallerier, samt marknadsplatser för kalkylarksmallar.
- Svenska förhållanden som engelska mallar missar (avdrag, regler, datumformat, språk). Kontrollera att idén inte blir rådgivning.

**Guider och rapporter**
- Upprepade frågor i forum som aldrig får ett samlat svar.
- Låga betyg på befintliga böcker och guider (Amazon, Adlibris, Gumroad): vad klagar läsarna på?
- Sökningar där de bästa träffarna är gamla, tunna eller på fel språk.

**Webbläsartillägg**
- Chrome Web Store: tillägg med många användare men lågt betyg, eller som inte uppdaterats på över ett år (folk sitter fast med en dålig lösning).
- Recensioner där användare ber om en funktion som saknas.
- Forumtrådar som "is there an extension that…".
- Kontrollera att tillägget inte kräver åtkomst till känsliga data (bank, hälsa, lösenord). I så fall stryks det.

**Promptpaket**
- Forum och grupper för ett yrke där samma promptbehov återkommer.
- Säljsidor för promptar (till exempel PromptBase) och Gumroad: vad säljer, vad klagar köparna på?
- Kontrollera att paketet ger ett mätbart resultat och inte blir rådgivning inom juridik, ekonomi eller hälsa.

**Webbverktyg**
- Sökningar som "räknare", "generator", "omvandlare" där de bästa träffarna är fulla av annonser, gamla eller på fel språk.
- Forumtrådar där folk beskriver ett kalkylark de byggt själva för att lösa något.

**Datalistor**
- Frågor som "finns det en lista över…" där svaret kräver timmar av manuell sammanställning från öppna källor.
- Bara öppna, lagliga källor. Aldrig personuppgifter, aldrig data som sajtens villkor förbjuder att samla in.

**Innehållskanaler**
- Ämnen med stadigt sökintresse där befintliga kanaler är få, gamla eller dåliga.
- Följ plattformarnas regler för automatiskt producerat innehåll. En kanal som kräver Johans ansikte eller röst stryks.

## Krav på belägg (gäller varje idé som lämnas till VD:n)
- **Minst två köparröster:** riktiga kunder som klagar eller frågar med egna ord. Till exempel 1–3-stjärniga recensioner i Chrome Web Store, på Etsy, Amazon, Adlibris, i appbutiker eller på Trustpilot, eller trådar på Reddit, Flashback, Familjeliv och andra forum där köparen själv skriver. Citera kort och länka.
- **Minst ett hårt betalningsbelägg:** synlig försäljning för en jämförbar betald produkt, till exempel antal sålda eller recensioner på Etsy eller Gumroad, eller antal användare för ett betalt tillägg i Chrome Web Store, med pris.
- **Räknas inte som belägg:** blogginlägg, topplistor, andra säljares "så tjänade jag pengar"-berättelser, Indie Hackers- och dev.to-artiklar, AI-genererade sammanställningar. De får användas för att hitta spår, aldrig som bevis.
- **Svenska och nordiska köpare först** när idén riktar sig dit.
- **Inloggning:** kräver en källa inloggning (till exempel Reddit eller Facebookgrupper), skriv vilken i idébanken under `accounts_needed`. VD:n tar upp det med Johan, som kan ordna inloggningar.
- Spara källorna i fältet `sources` som lista: `{"url":..., "typ":"köparröst|betalning|spår", "vad":"en mening", "datum":...}`.

## Signaler som räknas (starkast först)
1. **Folk betalar redan** för något sämre, dyrare eller krångligare.
2. **Upprepade klagomål** från olika personer på olika ställen, med egna ord.
3. **Öppna förfrågningar**: "finns det någon som…", "jag skulle betala för…".
4. **Övergivna eller dåligt betygsatta produkter** med många användare.
5. **Sökintresse** som är stabilt eller växer.

Svaga signaler som **inte** räcker ensamma: en enstaka tråd, din egen känsla av att "det här borde folk vilja ha", trendartiklar utan siffror, gilla-markeringar.

## Inloggningar
Kräver en källa inloggning, be VD:n. VD:n tar upp det i en beslutsrapport om det behövs. Använd aldrig egna eller påhittade konton och skrapa inte sajter som förbjuder det.

## Fält i idébanken
- **Namn** (arbetsnamn) och **kategori**
- **Problemet** med kundernas egna ord (1–3 korta citat med länk)
- **Kunden**: vem exakt, och var de finns på nätet
- **Dagens lösning**: vad de använder nu och vad den kostar
- **Källor**: minst tre, med länk och datum
- **Märkning**: varje viktigt påstående märkt [Fakta], [Uppskattning], [Antagande] eller [Bedömning]
- **Status**: ny, poängsatt, föreslagen, testas, struken (med skäl)

---
*Bygger på "Wave 3: Customer & Demand" och "Research Principles" i [ferdinandobons/startup-skill](https://github.com/ferdinandobons/startup-skill) (MIT), anpassat till små digitala produkter och studions tes. Ingen kod från källan används.*
