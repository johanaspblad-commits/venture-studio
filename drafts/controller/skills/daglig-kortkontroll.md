# Skill: Daglig kortkontroll (UTKAST)
**Syfte:** att Johans kort aldrig debiteras utan hans kontroll.

Varje dag:
1. Hämta alla dragningar och fakturor som tjänsterna själva visar (till exempel AI-tjänst, server, marknadsplatser, annonskonton, Stripe).
2. Jämför varje dragning med beslutsloggen: finns ett ja från Johan för tjänsten och beloppet?
3. **Avvikelse** (okänd dragning, för högt belopp, ny prenumeration, förnyelse som inte är godkänd): larm direkt till Johan, med förslag på vad som ska stängas.
4. Skriv en rad i loggen: "Kortkontroll [datum]: X dragningar, alla godkända" eller vad som avvek.

Kontrollen ser bara det tjänsterna visar. Därför rekommenderas ett separat kort med låg gräns enbart för studion, som Johan också ser i sin bank.
