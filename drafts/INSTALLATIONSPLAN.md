# Plan: installera MVP:n i studion (förslag, inget gjort)

Inget av detta görs förrän Johan sagt ja. Hela installationen kostar inga nya pengar: den använder servern och AI-taken som redan är godkända.

## Steg 1. Säkerhetsspärrar först
Inget i studion får kunna spendera pengar innan de här finns och är testade.
- **Nödstopp-knapp** på Johans översiktssida. Den pausar alla agenter och rutiner i Paperclip och spärrar alla AI-nycklar. Bara Johan kan slå på igen. Testas med ett riktigt tryck.
- **Hårda tak på AI-nycklarna** hos OpenRouter, per agent, till de belopp Johan godkänt.
- **Beslutslogg** i venture-databasen: varje ja från Johan med tjänst och belopp.
- **Daglig kortkontroll** som rutin för Controllern, som jämför dragningar med beslutsloggen och larmar Johan.

## Steg 2. Databasen
Nya tabeller: idébank (`idea`), lärdomsbank (`learning`) och beslutslogg. Inga befintliga data tas bort.

## Steg 3. Agenternas instruktioner
- Tesen/Personalhandbok ersätter `agents/_gemensamt.md`.
- De sex rollbeskrivningarna ersätter dagens korta instruktioner.
- Skillsen läggs som filer som varje agent läser, plus Googles `chrome-extensions` oförändrad.
- Gamla väntelistesidan pausas (den följer inte längre det nya flödet).

## Steg 4. Rutiner
- Strategen: idéjakt en gång i veckan.
- VD:n: nattlig genomgång varje natt, veckosummering på söndagar.
- Controllern: kortkontroll varje dag.
- QA och Tillväxt: startas av VD:n när det finns något att göra.

## Steg 5. Johans översikt
En sida med tre delar: beslut att ta (rapporterna med ja, nej och ändra), en rad per produkt med intäkter och kostnader, samt nödstoppet. Paperclip behöver Johan aldrig öppna.

## Steg 6. Provkörning utan pengar
En hel runda från idé till rapport: Strategen letar, VD:n väljer och skriver en riktig beslutsrapport, QA granskar, Johan läser. Inget byggs eller köps förrän Johan säger ja till en rapport.
