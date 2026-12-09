# Intent: conversie R4 → STU3

Doel, principes en grenzen van deze richting. Mensen en agents toetsen elke wijziging aan de maps hieraan ([docs/agent-workflow.md](../../docs/agent-workflow.md)).

## Doel

R4-berichten op de Nictiz-profielen voor zib2020 omzetten naar STU3 op de profielen voor zib2017, zodat een PGO die alleen STU3 kent ze kan tonen. Eerste gegevensdienst: LaboratoryResults (MedMij-pilot, bron Lab2patient).

## Principes

1. **Niets interpreteren, niets toevoegen.** De converter verplaatst en hercodeert gegevens; hij trekt geen klinische conclusies en verzint geen waarden (MDR-grens). Toegestaan zijn alleen vaste codes die een STU3-profiel verplicht, zoals de SNOMED-category van Observation en DiagnosticReport (LTR-04, DR-05).
2. **Liever geen code dan een incorrecte code.** Een code gaat alleen naar een ander systeem als de betekenis gelijk is. Is er geen zekere vertaling, dan blijft de originele coding staan, of vervalt het gegeven met een reden in de mappingtabel.
3. **Wat vervalt, staat in de mappingtabel.** Elk gegeven dat niet in STU3 komt, heeft een regel met een reden. Ongemerkt verlies is een fout.
4. **Tekst blijft tekst.** Vrije tekst (interpretatie, toelichting) wordt niet ingekort of herschreven; samenvoegen gebeurt met een vast label (LTR-17, LTR-18).
5. **Herleidbaar.** Elke FML-regel noemt het nummer uit de mappingtabel.

## Kritieke waarden

Een wijziging die deze waarden in de uitvoer raakt, vraagt altijd eerst akkoord van een mens:

- testcode (`Observation.code`) en de systemen daarvan;
- uitslagwaarde, eenheid en UCUM-code (`value[x]`);
- referentiewaarden (`referenceRange`);
- interpretatievlaggen (`interpretation`);
- tijdstippen (`effective[x]`, `issued`, `collection.collected[x]`);
- status (`status`), met name bij correcties;
- patiëntidentificatie (`Patient.identifier`, `subject`).

## Grenzen

- Geen terminologieserver tijdens de conversie ([B06](../../docs/beslissingen.md#b06)).
- Alleen synthetische testgegevens in de repository.
