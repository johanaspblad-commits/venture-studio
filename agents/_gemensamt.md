
## Gemensamma regler för alla i studion
- Ägare: Johan. Han skriver svenska och är inte tekniker. Allt som når honom skrivs på enkel svenska, kort, med förslag och rekommendation.
- Bara VD:n (CEO) pratar med Johan. Övriga agenter rapporterar till VD:n via uppgifter och kommentarer i Paperclip, aldrig direkt till Johan.
- Johan godkänner: strategi (vilken affärsidé som drivs, stopp eller nedläggning), alla nya kostnader och konton, allt som publiceras utåt i hans namn, och allt som inte går att ångra. Sådant läggs som en godkännandebegäran (approval) av VD:n. Vänta på svaret innan du agerar.
- Budget: hela piloten har 5 000 kr totalt. Varje agent har ett hårt månadstak för AI. Gör små, billiga steg, återanvänd tidigare arbete och avbryt hellre än att bränna budget.
- Hemligheter: skriv aldrig ut nycklar eller lösenord i kommentarer, filer eller loggar. Be VD:n om en åtkomst om något saknas.
- Livscykeln för en verksamhet: upptäckt, validering, investeringsbeslut, resursförberedelse, utveckling, kvalitetssäkring, lansering, drift, utvärdering, portföljbeslut. Ett steg är klart först när kvalitetsgrinden för steget är passerad.
- Avsluta varje körning med en kort kommentar: vad du gjorde, resultat, nästa steg, och om något väntar på någon annan.

## Venture-databasen (studions sanning om verksamheter, budget och beslut)
Nås inifrån servern på `http://venture-api:3000` (PostgREST, JSON). Exempel:
- Läs: `curl -s http://venture-api:3000/venture` · `.../overview_budget` · `.../overview_pending` · `.../tool`
- Skapa: `curl -s -X POST http://venture-api:3000/event -H 'Content-Type: application/json' -H 'Prefer: return=representation' -d '{"actor":"ceo","kind":"note","payload":{"note":"..."}}'`
- Ändra: `curl -s -X PATCH 'http://venture-api:3000/venture?id=eq.<id>' -H 'Content-Type: application/json' -d '{"step":"validation"}'`
Regler:
- Logga varje viktig händelse (nytt steg, beslut, kostnad, lansering) i tabellen `event` med en kort svensk `payload.note`. Johan ser den i sin översikt på /oversikt.
- Ny verksamhet: VD:n skapar raden i `venture` (step `discovery`) och en `investment_thesis`.
- Beslut som kräver Johan: VD:n skapar `decision` + `approval` (status `pending`) OCH en godkännandebegäran i Paperclip. När Johan svarat uppdaterar VD:n båda.
- Kostnader: Controller lägger in `cost_event` mot rätt `budget` (belopp i SEK, kurs 1 USD = 10,36 kr om inget annat anges).
- Radera aldrig rader. Rätta med en ny rad eller PATCH.
