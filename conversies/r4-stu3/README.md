# Conversie R4 → STU3

Zet R4-resources op de Nictiz-profielen voor zib2020 om naar STU3-resources op de Nictiz-profielen voor zib2017.

> **Status:** eerste versie. Voor LaboratoryResults zijn er maps voor alle resources; ze zetten de 7 testberichten om. De uitvoer is nog niet gevalideerd tegen de STU3-profielen (zie [Nog te valideren](#nog-te-valideren)).

| | Bron | Doel |
| --- | --- | --- |
| FHIR-versie | R4 (4.0.1) | STU3 (3.0.2) |
| Profielen | `nictiz.fhir.nl.r4.nl-core` 0.12.0-labtrial.1, `nictiz.fhir.nl.r4.labexchange` 4.0.0-beta.2 (Lab2patient) | `nictiz.fhir.nl.stu3.zib2017` 2.4.0 (MedMij LaboratoryResults 2020.01) |
| Context van de Validator | `-version 4.0` | doeltypes uit `hl7.fhir.xver.r4` 1.2.0 |
| Canonical van de Bundle-map | | `http://medmij.nl/fhir/StructureMap/r4-stu3-Bundle` |

## Gegevensdiensten

| Gegevensdienst | Status |
| --- | --- |
| LaboratoryResults | maps gebouwd, uitvoer in [tests/LaboratoryResults/expected](tests/LaboratoryResults/README.md#verwachte-uitvoer-in-expected); nog niet gevalideerd |

## Profielen voor LaboratoryResults

Voorlopig; afgeleid uit het bronmateriaal van Lab2patient.

| Resource | Van (R4) | Naar (STU3) | Map |
| --- | --- | --- | --- |
| Observation | `nl-core-LaboratoryTestResult` | `zib-LaboratoryTestResult-Observation` | `LaboratoryTestResult` |
| DiagnosticReport | `lu-LaboratoryTestResult-DiagnosticReport` | `zib-LaboratoryTestResult-DiagnosticReport` | `LaboratoryTestResult-DiagnosticReport` |
| ServiceRequest | `lu-OrderData` | valt voorlopig weg ([B10](../../docs/beslissingen.md#b10)) | |
| Specimen | `nl-core-LaboratoryTestResult.Specimen` | `zib-LaboratoryTestResult-Specimen` | `LaboratoryTestResult.Specimen` |
| Patient | `nl-core-Patient` | `nl-core-patient` | `Patient` |
| Practitioner | `nl-core-HealthProfessional-Practitioner` | `nl-core-practitioner` | `HealthProfessional-Practitioner` |
| PractitionerRole | `nl-core-HealthProfessional-PractitionerRole` | `nl-core-practitionerrole` | `HealthProfessional-PractitionerRole` |
| Organization | `nl-core-HealthcareProvider-Organization` | `nl-core-organization` | `HealthcareProvider-Organization` |

## Indeling

```text
INTENT.md      doel, principes en grenzen van deze conversie (voor mensen en agents)
conversie.env  FHIR-versie, packages en Bundle-map voor scripts/test.sh
maps/          FML-maps (Bundle.map, resources/<Type>/<map>.map, datatypes/)
mappings/      per map de regels en keuzes (.md)
tests/         per gegevensdienst: bron/, input/, expected/
```

## Testen

```bash
scripts/test.sh r4-stu3                  # vergelijkt de uitvoer met expected/
UPDATE=1 scripts/test.sh r4-stu3         # schrijft expected/ opnieuw; daarna de diff reviewen
```

Het script start de Validator als HTTP-dienst met `-version 4.0 -tx n/a`, laadt `hl7.fhir.xver.r4` 1.2.0 en alle maps, en stuurt elk bericht in `input/` door de Bundle-map.

## Opbouw van de maps

- `Bundle.map` stuurt elke entry naar de map van het resourcetype. Observation, DiagnosticReport en Specimen alleen als het profiel van Lab2patient in `meta.profile` staat; ServiceRequest en andere entries vervallen (BUN-04, [B10](../../docs/beslissingen.md#b10)).
- `datatypes/` bevat de algemene regels (ALG-xx): systemen van HL7-codes, extensies, Identifier, Reference, HumanName, Address, ContactPoint, Quantity, Annotation en de gemeenschappelijke DomainResource-elementen.
- Narrative gaat via de HL7-map `http://hl7.org/fhir/StructureMap/*4to3` (`Narrative`); die is te importeren ([B07](../../docs/beslissingen.md#b07)).

## Nog te valideren

Hier was geen toegang tot `packages.fhir.org` en tx.fhir.org. Wat nog moet gebeuren, lokaal of in CI:

1. **Uitvoer valideren tegen de STU3-profielen**, met `validator_cli.jar tests/LaboratoryResults/expected/*.json -version 3.0 -ig nictiz.fhir.nl.stu3.zib2017#2.4.0`. Verwachte aandachtspunten: verplichte slices (category van Observation en DiagnosticReport), de extensie `code-specification` en het Nictiz-systeem `organization-type`.
2. **Terminologie**: codes die van systeem veranderen (v3-ObservationInterpretation → v2-0078, v2/v3-systemen naar `http://hl7.org/fhir/v2/` en `/v3/`) controleren tegen de STU3-waardelijsten.
3. **Review van `expected/`** door een mens, regel voor regel tegen de mappingtabel.
4. **Niet gebouwd**: ALG-22 (referentie naar PractitionerRole als performer), SampledData en Attachment als `value[x]`, de Device-bron van Specimen (V9) en het isolaat-profiel (V8).

