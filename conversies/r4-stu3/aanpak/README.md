# Aanpak: agents op R4 → STU3, LaboratoryResults

Hoe de [agent-workflow](../../../docs/agent-workflow.md) ([B11](../../../docs/beslissingen.md#b11)) concreet wordt toegepast op de eerste conversie. De workflow zelf blijft versie-agnostisch; alles wat specifiek is voor deze richting staat hier.

> **Status:** voorstel. Er is nog niets van gebouwd. Na akkoord gaan de intent en de configuratie naar `conversies/r4-stu3/INTENT.md` en `conversie.yaml`, zoals de workflow voorschrijft.

## Uitgangssituatie

| Wat | Stand |
| --- | --- |
| Mappingtabel | [`mappings/mappingtabel.md`](../mappings/mappingtabel.md): concept, 120 regels (ALG, BUN, LTR, DR, SPC, PAT, PRA, PRR, ORG). Van de open vragen zijn V1 tot en met V5, V7 en V10 uitgezocht of besloten; V6, V8 en V9 liggen bij Jasper |
| Testmateriaal | 7 R4-Bundles in [`tests/LaboratoryResults/input/`](../tests/LaboratoryResults/README.md), synthetisch; `expected/` bestaat nog niet |
| Maps | Geen |
| Fundament (CLAUDE.md, subagents, CI, CODEOWNERS) | Geen |

Het voorwerk van de analist is dus grotendeels gedaan; de regels hebben alleen nog geen status. Daar begint het.

## Intent voor deze richting

**Doel.** R4-berichten van Lab2patient (zib2020) omzetten naar MedMij LaboratoryResults 2020.01 (STU3, zib2017), zodat een PGO die alleen STU3 kent labuitslagen kan tonen in de pilot.

**Domeinprincipes**, die de reviewer-agent op elke pull request toetst:

1. **Niets interpreteren, niets toevoegen** (MDR-grens). Alleen vaste codes die een STU3-profiel verplicht, zoals de SNOMED-category (LTR-04, DR-05), mogen erbij.
2. **Liever geen code dan een incorrecte code** (REUSE-LAB). Een code gaat alleen naar een ander systeem bij gelijke betekenis.
3. **Wat vervalt, heeft een regel met een reden.** Ongemerkt verlies is een fout.
4. **Vrije tekst blijft ongewijzigd**; samenvoegen alleen met een vast label (V7).

**Kritieke waarden.** Elke wijziging die deze waarden raakt, valt in de zone *eerst voorstel*: testcode, uitslagwaarde met eenheid, referentiewaarden, interpretatievlaggen, tijdstippen (`effective`, `issued`, afnamemoment), status (ook bij correcties) en patiëntidentificatie.

## Configuratie

Voorstel voor `conversies/r4-stu3/conversie.yaml`. Scripts en CI lezen alleen dit bestand; ze kennen zelf geen versies.

```yaml
bron:
  fhir: "4.0"
  packages: [nictiz.fhir.nl.r4.labexchange#4.0.0-beta.2]
doel:
  fhir: "3.0"
  packages: [nictiz.fhir.nl.stu3.zib2017#2.4.0]
transform:
  packages: [hl7.fhir.xver.r4#1.2.0]   # STU3-doeltypes in R4-context (B05)
  bundle-map: http://medmij.nl/fhir/StructureMap/r4-stu3-Bundle
gegevensdiensten: [LaboratoryResults]
```

## Rollen in deze conversie

| Rol | Eerste opdracht hier |
| --- | --- |
| Analist | Elke regel in de mappingtabel een status geven (*akkoord*, *voorstel*, *open*) en een bron. Voor V1 tot en met V10 opties met aanbeveling uitwerken. Geen nieuwe regels zonder aanleiding uit profiel, Zibtranslate of testmateriaal. |
| Mapper | FML schrijven voor regels met status *akkoord*, map voor map, in de volgorde hieronder. |
| Testdata | Afgeleide berichten in `input/` voorstellen voor regels die nu – hebben in de kolom Getest, te beginnen met de kritieke waarden (bijvoorbeeld `valueCodeableConcept`, `Range`, `component`). |
| Reviewer | Elke pull request toetsen aan de domeinprincipes hierboven en aan de regelnummers. |

## Beslismomenten

Wat Jasper (of een aangewezen reviewer) beslist, en wanneer. De analist bereidt elke beslissing voor met opties en aanbeveling in een pull request met label `besluit-nodig`.

| Moment | Beslissing | Blokkeert |
| --- | --- | --- |
| Start | Deze aanpak; het fundament (stap 1) | Alles |
| Na stap 2 | Status per regelgroep in de mappingtabel | Bouwen van die groep |
| Voor Observation (stap 6) | V6: komt de uitvoerder (PPRF) mee in `performer`, of alleen het verantwoordelijke laboratorium (RESP)? | LTR-11, LTR-12 |
| Bij akkoord op deze aanpak | V8 en V9: vallen microbiologie (isolaat), bronmonster (Device) en Location in de eerste slice? Zo niet, dan krijgen die regels status *open* en vallen ze buiten de eerste dekkingseis | SPC-04, SPC-06, PRR-05 |
| Per pull request | Eerste versie en elke wijziging van `expected/` | Merge |

**Zones voor deze richting.** In de eerste slice staat alles behalve documentatie op *eerst voorstel* (workflow, iteratiestap 2). Daarna is de verwachting:

| Zone | Regels |
| --- | --- |
| Volledige autonomie | Regels met "HL7." (basisconversie), ALG-20 en ALG-21, meta en id's, namen, adressen, telecom zonder codes |
| Begeleide autonomie | Hernoemde extensies van Nictiz (ALG-10 tot en met ALG-15) |
| Eerst voorstel | Codesystemen (ALG-01 tot en met ALG-04), alle regels met "Vervalt", LTR-04, LTR-11 tot en met LTR-18, DR-05 en DR-06, SPC-14, alles in de kritieke waarden |

## Werkvolgorde

Elke stap is één issue en één kleine pull request.

1. **Fundament.** `CLAUDE.md`, de vier subagents, `.claude/settings.json`, CODEOWNERS, branch protection, `conversie.yaml`, `INTENT.md` en een CI met poort 1 en 2. Samen met Jasper.
2. **Mappingtabel op status.** Analist zet de regels op status en legt de beslismomenten voor.
3. **Datatypes en Organization.** De eerste map met weinig betekenisrisico, om de keten (compileren, omzetten, `expected/`, review) te beproeven. Poort 3 (valideren) en 5 (regressie) gaan hier aan.
4. **Patient, Practitioner, PractitionerRole.**
5. **Specimen en DiagnosticReport.**
6. **Observation.** Na V6; de meeste kritieke waarden. Poort 4 (dekking) moet hier aan staan.
7. **Bundle.** Entries per profiel naar de juiste map; ServiceRequest vervalt (B10).
8. **Evaluatie.** Welke voorstellen zijn steeds ongewijzigd goedgekeurd (een zone omhoog), welke fouten herhaalden zich (een harde constraint).

## Klaar

De slice is klaar als alle 7 berichten omzetten, de uitvoer zonder fouten valideert tegen `nictiz.fhir.nl.stu3.zib2017` 2.4.0, de dekking 100% is voor alle regels behalve de regels met status *open*, en Jasper `expected/` heeft goedgekeurd.
