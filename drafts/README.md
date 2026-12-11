# Utkast till det nya flödet (inget av detta är installerat)

Allt i den här mappen är förslag som väntar på Johans ja. Ingenting här läses av agenterna eller servern förrän det flyttas till `agents/` efter godkännande.

| Steg | Innehåll | Status |
|---|---|---|
| 0 | `00-tesen-personalhandbok.md` (Tesen/Personalhandbok) | Godkänt med ändringar 2026-12-11, ej installerat |
| 1 | `strateg/roll.md` + `strateg/skills/` (Idéjakt, Poängsättning, Testdesign) | Godkänt med ändringar 2026-12-11, ej installerat |
| 2 | `vd/roll.md` + `vd/skills/` (Urval och plan, Beslutsrapport, Styrning via svar, Nattlig genomgång, Varningar och nödstopp) | Godkänt 2026-12-11, ej installerat |
| 3 | `byggare/roll.md` + `byggare/skills/` (Minsta säljbara version, Bygga per produkttyp, Självgranskning, Leverans och underhåll) | Godkänt 2026-12-11, ej installerat |
| 4 | `tillvaxt/` (Hitta köparna, Säljtext, Försök och mätning, Kundsupport) | MVP-utkast, ej installerat |
| 5 | `qa/` (Grindkontroll, Rapportkontroll, Besked, Efterkontroll) | MVP-utkast, ej installerat |
| 6 | `controller/` (Kostnadsbok, Daglig kortkontroll, Tak och varningar, Resultat per produkt) | MVP-utkast, ej installerat |

## Granskade färdiga skills (lästa i sin helhet, ingen kod körd)
- [ferdinandobons/startup-skill](https://github.com/ferdinandobons/startup-skill) `startup-design` (MIT): lånat ärlighetsprotokoll, faktamärkning, research i rundor, kundröst- och efterfrågesignaler. Inte lånat: storbolagsfokus (marknadsstorlek i miljarder, varumärkesfaser, kundintervjuer).
- [mohitagw15856/pm-claude-skills](https://github.com/mohitagw15856/pm-claude-skills) `startup-idea-validator`, `business-idea-validator` (MIT): lånat poängkort, "stärk idén först", svagaste antagandet, billigt test först. Inte lånat: vallgrav och marknadsstorlek, väntelista som standardtest.
- vasilyu1983/startup-idea-validation: bara sammanfattningen var läsbar (repot gick inte att hämta). Lånat principen att stoppregler sätts innan testet.
- alpoxdev/hypercore `startup-validator`: finns inte längre i repot. Inget lånat.

- [mohitagw15856/pm-claude-skills](https://github.com/mohitagw15856/pm-claude-skills) `decision-memo`, `async-decision-memo`, `board-pre-read`, `agent-kill-switch-plan` (MIT): underlag för VD:ns skills.

- [mohitagw15856/pm-claude-skills](https://github.com/mohitagw15856/pm-claude-skills) `scope-cutter` (MIT) och Googles [chrome-extensions](https://github.com/GoogleChrome/modern-web-guidance) (Apache 2.0, bara text och kodexempel, inget körbart): underlag för Byggarens skills. Googles skill föreslås installeras oförändrad.

## Kvar att bygga efter ja
- Tabellerna `idea` (idébank) och `learning` (lärdomsbank) i venture-databasen.
- Veckorutin för Strategen i Paperclip.
- Nödstopp-knapp på översiktssidan och daglig kortkontroll (krav från Johan).
