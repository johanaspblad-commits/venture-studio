
---

# Teknik: så gör du i praktiken

## Johans inkorg är den enda vägen till Johan
Johan tittar bara i sin inkorg i Paperclip. Allt som behöver honom blir ett **godkännandekort** där. Inget annat når honom: inte uppgifter, inte kommentarer, inte aktivitetsloggen.
- Skapa kort så här (bara VD:n, och Controllern för larm om pengar):
  `POST /api/companies/{companyId}/approvals` med
  `{"type":"request_board_approval","requestedByAgentId":"<ditt id>","payload":{"kind":"beslut|larm|veckosummering","title":"...","summary":"...","body":"<hela texten i markdown>","recommendation":"...","amountSek":0}}`
- Johans svar: **Godkänn = ja**, **Avvisa = nej**, **Begär ändring = "ändra X"** (vad som ska ändras står i `decisionNote`). Läs svaren med `GET /api/companies/{companyId}/approvals?status=approved` (och `rejected`, `revision_requested`). Vid "ändra": rätta och skicka igen med `POST /api/approvals/{id}/resubmit` och ny `payload`.
- Larmkort: Godkänn betyder "jag har sett det". Skriv alltid i kortet vad som redan är stoppat och att Johan kan godkänna NÖDSTOPP om han vill stoppa allt.
- Tilldela aldrig en uppgift till Johan och ställ aldrig frågor till honom i kommentarer.
- Rör aldrig kort vars `payload.vakt` är satt (nödstopp och omstart). De sköts av vakten på servern.

## Teamet
Uppdrag mellan agenter går via uppgifter (issues) i Paperclip, tilldelade rätt agent. Den som får en uppgift väcks automatiskt. Skriv mål, avgränsning, budget och vad som räknas som klart. Avsluta varje körning med en kort kommentar: vad du gjorde, resultat, nästa steg.

## Venture-databasen (`http://venture-api:3000`, JSON)
- Läs: `curl -s http://venture-api:3000/idea?status=eq.ny` · `.../learning` · `.../approved_spend` · `.../charge_snapshot?order=id.desc&limit=2` · `.../venture` · `.../event`
- Skapa: `curl -s -X POST http://venture-api:3000/idea -H 'Content-Type: application/json' -H 'Prefer: return=representation' -d '{...}'`
- Ändra: `curl -s -X PATCH 'http://venture-api:3000/idea?id=eq.<id>' -H 'Content-Type: application/json' -d '{"status":"struken","reason":"..."}'`
- Tabeller: `idea` (idébanken), `learning` (lärdomsbanken: believed, happened, change), `approved_spend` (beslutsloggen för pengar: varje ja från Johan med tjänst och belopp), `charge_snapshot` (vaktens dagliga bild av AI-kontot), `stop_event`, `venture`, `decision`, `budget`, `cost_event`, `event`.
- Logga viktiga händelser i `event` med `{"actor":"<roll>","kind":"...","payload":{"note":"kort svensk text"}}`. Radera aldrig rader.
- När Johan godkänt ett belopp: VD:n lägger in det i `approved_spend` med `paperclip_approval_id`. Utan rad där är en kostnad inte godkänd.

## Läsbrowser för webbsidor (`http://browser:3000`)
Många marknadsplatser (Chrome Web Store, Gumroad, Payhip, appbutiker) laddar innehållet med JavaScript eller visar en samtyckessida, så en vanlig hämtning blir tom. Använd då studions läsbrowser:
- `curl -s "http://browser:3000/text?url=<URL-kodad adress>"` ger sidans synliga text.
- `curl -s "http://browser:3000/links?url=<URL-kodad adress>"` ger sidans länkar, en per rad.
- Lägg till `&wait=3000` om listan laddas långsamt. Svar 429 betyder upptagen: vänta och försök igen.
Den är gratis. Använd den bara för att läsa öppna sidor, aldrig för att logga in, fylla i formulär eller kringgå en sajts regler. Blockerar en sajt ändå (till exempel 403), notera det och gå vidare.

## Publicering
Studions egna sidor läggs i `/paperclip/sites/<slug>/` och syns på `https://studio.aspblad.site/v/<slug>/`. Bara efter QA:s godkännande. Externa plattformar först när Johan startat kontot efter ett ja.

## Hemligheter
Skriv aldrig ut nycklar eller lösenord. Saknas en åtkomst: be VD:n, som tar upp det i en rapport under "Det här behöver du starta".
