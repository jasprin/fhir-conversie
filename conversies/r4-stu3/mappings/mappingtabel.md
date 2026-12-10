# Mappingtabel LaboratoryResults R4 → STU3

Welke R4-elementen van Lab2patient naar welke STU3-elementen van MedMij LaboratoryResults 2020.01 gaan, per resource. Dit document komt vóór de FML ([B08](../../../docs/beslissingen.md#b08)).

> **Status:** concept, nog niet gebouwd. Open vragen staan [onderaan](#open-vragen).

| | R4 (bron) | STU3 (doel) |
| --- | --- | --- |
| Standaard | Lab2patient, technisch ontwerp v2.0.0-beta.1 | MedMij [LaboratoryResults 2020.01](https://informatiestandaarden.nictiz.nl/wiki/MedMij:V2020.01/FHIR_LaboratoryResults) |
| Packages | `nictiz.fhir.nl.r4.labexchange` 4.0.0-beta.2, `nictiz.fhir.nl.r4.nl-core` en `.zib2020` 0.12.0-labtrial.1 | `nictiz.fhir.nl.stu3.zib2017` 2.4.0 |
| Zibs | publicatie 2020 | publicatie 2017 |

## Profielen

| Resource | R4-profiel | STU3-profiel | Regels |
| --- | --- | --- | --- |
| Observation | `nl-core-LaboratoryTestResult` | `zib-LaboratoryTestResult-Observation` | [LTR](#observation) |
| DiagnosticReport | `lu-LaboratoryTestResult-DiagnosticReport` | `zib-LaboratoryTestResult-DiagnosticReport` | [DR](#diagnosticreport) |
| Specimen | `nl-core-LaboratoryTestResult.Specimen` | `zib-LaboratoryTestResult-Specimen` | [SPC](#specimen) |
| Patient | `nl-core-Patient` | `nl-core-patient` | [PAT](#patient) |
| Practitioner | `nl-core-HealthProfessional-Practitioner` | `nl-core-practitioner` | [PRA](#practitioner) |
| PractitionerRole | `nl-core-HealthProfessional-PractitionerRole` | `nl-core-practitionerrole` | [PRR](#practitionerrole) |
| Organization | `nl-core-HealthcareProvider-Organization` | `nl-core-organization` | [ORG](#organization) |
| ServiceRequest | `lu-OrderData` | geen; valt weg ([B10](../../../docs/beslissingen.md#b10)) | [BUN-05](#bundle) |

De R4-profielen staan onder `http://nictiz.nl/fhir/StructureDefinition/`. Van de STU3-profielen staan de `zib-`profielen onder `http://nictiz.nl/fhir/StructureDefinition/` en de `nl-core-`profielen onder `http://fhir.nl/fhir/StructureDefinition/`.

## Leeswijzer

- **Basisconversie.** Wat hier niet staat, gaat zoals de maps van HL7 (`http://hl7.org/fhir/StructureMap/<Resource>4to3` in `hl7.fhir.xver.r4` 1.2.0, [B07](../../../docs/beslissingen.md#b07)). In de kolom **Regel** betekent "HL7" dat de basisconversie het al goed doet; wij hoeven er niets voor te maken.
- **Zib-concepten** staan als `NL-CM:<nummer>`. De verschillen tussen zib2020 en zib2017 komen uit [Zibtranslate](https://github.com/Nictiz/Zibtranslate/tree/main/zib2017-2020/mapping/md), kolom "TRANSLATIE_spec_terug".
- **Getest:** ✓ = het testmateriaal in [tests/LaboratoryResults](../tests/LaboratoryResults/README.md) dekt de regel; – = niet gedekt.
- **Vervalt** betekent dat het gegeven niet in de STU3-uitvoer komt. Elke regel die iets laat vervallen, zegt waarom.

## Algemeen

Regels voor alle resources: profielen, codesystemen, extensies en datatypes.

### Codesystemen

De basisconversie van HL7 neemt `Coding.system` ongewijzigd over. Codesystemen van HL7 hebben in R4 een andere URL dan in STU3; zonder deze regels is de uitvoer ongeldig.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| ALG-01 | `http://terminology.hl7.org/CodeSystem/v2-<tabel>` | `http://hl7.org/fhir/v2/<tabel>` | Systeem vervangen; code en display blijven. | Bijvoorbeeld v2-0074 in DiagnosticReport.category. | ✓ |
| ALG-02 | `http://terminology.hl7.org/CodeSystem/v3-<naam>` | `http://hl7.org/fhir/v3/<naam>` | Idem. | Onder meer AdministrativeGender, AddressUse, NullFlavor. Uitzondering: ObservationInterpretation, zie LTR-16. | ✓ |
| ALG-03 | `http://terminology.hl7.org/CodeSystem/<naam>` | `http://hl7.org/fhir/<naam>` | Idem, volgens een vaste lijst in de map: `observation-category`, `data-absent-reason`, `referencerange-meaning`. | Dit zijn de systemen van HL7 buiten v2 en v3 die de R4-profielen en basisbindingen voor deze resources gebruiken (V1). Een ander `terminology.hl7.org`-systeem in de uitvoer is een fout in poort 3. | ✓ |
| ALG-04 | Alle andere systemen | Ongewijzigd | | SNOMED, LOINC, UCUM, NHG-tabel 45, de OID's en de NamingSystems van Nictiz en `fhir.nl` zijn in beide versies gelijk. `Coding.version` blijft. | ✓ |

### Extensies

De basisconversie neemt alle extensies over, ook die alleen in R4 bestaan. De extensies hieronder krijgen de STU3-URL of vervallen. Extensies van HL7 die in beide versies dezelfde URL hebben, gaan ongewijzigd mee: `humanname-own-name`, `-own-prefix`, `-partner-name`, `-partner-prefix`, `-assembly-order`, `iso21090-EN-qualifier`, `iso21090-ADXP-*`, `data-absent-reason` en `patient-nationality`.

| # | R4-extensie | STU3 | Toelichting | Getest |
| --- | --- | --- | --- | --- |
| ALG-10 | `http://nictiz.nl/fhir/StructureDefinition/ext-CodeSpecification` | `http://nictiz.nl/fhir/StructureDefinition/code-specification` | Alleen de URL verandert. Codes in de waarde volgen ALG-01 tot en met ALG-04. Voor ContactPoint, zie ALG-36. | ✓ (`Patient.gender`) |
| ALG-11 | `http://nictiz.nl/fhir/StructureDefinition/ext-AddressInformation.AddressType` | `http://nictiz.nl/fhir/StructureDefinition/zib-AddressInformation-AddressType` | Alleen de URL verandert. | ✓ |
| ALG-12 | `http://nictiz.nl/fhir/StructureDefinition/ext-Comment` | `http://nictiz.nl/fhir/StructureDefinition/Comment` | Alleen de URL verandert, waar STU3 de extensie kent (Patient.communication). Op ContactPoint vervalt hij, zie ALG-37. | – |
| ALG-13 | `http://hl7.org/fhir/StructureDefinition/patient-proficiency` | `http://nictiz.nl/fhir/StructureDefinition/patient-proficiency` | Alleen de URL verandert. | – |
| ALG-14 | `http://nictiz.nl/fhir/StructureDefinition/ext-AnatomicalLocation.Laterality` | `http://nictiz.nl/fhir/StructureDefinition/BodySite-Qualifier` | Zie SPC-13. | – |
| ALG-15 | `http://nictiz.nl/fhir/StructureDefinition/ext-LaboratoryTestResult.Specimen.Morphology` | `http://nictiz.nl/fhir/StructureDefinition/BodySite-Morphology` | Zie SPC-13. | – |
| ALG-16 | `http://hl7.org/fhir/StructureDefinition/event-performerFunction` | Vervalt | Bestaat niet in STU3. Wordt gebruikt om performers te onderscheiden, zie LTR-11 en LTR-12. | ✓ |
| ALG-17 | `http://hl7.org/fhir/StructureDefinition/observation-sequelTo` | `Observation.related` | Zie LTR-24. | – |
| ALG-18 | Andere extensies, die niet in deze tabel en niet bij een resource staan | Vervalt | Een R4-extensie in een STU3-resource is ongeldig of onbekend. Zie V2. | – |

### Datatypes

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| ALG-20 | `meta.profile` | `meta.profile` | Het STU3-profiel uit de tabel [Profielen](#profielen). Andere profielen vervallen. | Een R4-profiel is in STU3 ongeldig. | ✓ |
| ALG-21 | `Reference.reference`, `.display`, `.identifier` | Gelijk | HL7. `Reference.type` vervalt (bestaat niet in STU3). | De `urn:uuid:`-referenties blijven geldig, want de `fullUrl`'s blijven gelijk (BUN-02). | ✓ |
| ALG-22 | `Reference` naar PractitionerRole, op een plek waar STU3 alleen Practitioner toestaat | `reference` naar de Practitioner van die PractitionerRole, met extensie `http://nictiz.nl/fhir/StructureDefinition/practitionerrole-reference` naar de PractitionerRole | Omzetten. | STU3 kan op die plekken niet direct naar PractitionerRole verwijzen; Nictiz gebruikt daarvoor de extensie. Geldt voor `Observation.performer`, `DiagnosticReport.performer` en `Patient.generalPractitioner`. Zie V3. | – |
| ALG-23 | `Identifier`, `Quantity`, `Period`, `CodeableConcept` | Gelijk | HL7. | | ✓ |
| ALG-24 | `Annotation` (`note`) | Afhankelijk van het element | Zie LTR-18 en SPC-16. | In STU3 is `Observation.comment` een string, `Specimen.note` een Annotation. | ✓ |

**Naamgegevens (HumanName).** R4 `nl-core-NameInformation` → STU3 `nl-core-humanname`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| ALG-30 | HumanName met `use` = `official` (slice nameInformation) | HumanName | HL7. `text`, `family` met de extensies voor eigen naam, partnernaam en voorvoegsels, `given` met `iso21090-EN-qualifier` en `humanname-assembly-order` blijven gelijk. | | ✓ |
| ALG-31 | HumanName met `use` = `usual` (slice nameInformation-GivenName, Roepnaam NL-CM:20.4.6) | `given` met kwalificatie `CL` in de officiële HumanName | De roepnaam gaat naar de officiële naam. Zonder officiële naam blijft hij een eigen HumanName. | In zib2017 is Roepnaam een `given` met kwalificatie CL; in zib2020 een aparte HumanName. | – |
| ALG-32 | `prefix`, `suffix` (Titels, NL-CM:20.4.12) | Gelijk | HL7. | Titels is nieuw in zib2020; in STU3 zijn het gewone FHIR-elementen zonder zib-concept. | – |

**Adresgegevens (Address)** en **Contactgegevens (ContactPoint).** R4 `nl-core-AddressInformation` en `nl-core-ContactInformation-*` → STU3 `nl-core-address` en `nl-core-contactpoint`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| ALG-33 | Address: `line` met de `iso21090-ADXP-*`-extensies, `city`, `district`, `postalCode`, `country`, `use`, `type` | Gelijk | HL7. | | ✓ |
| ALG-34 | Address: extensie `ext-AddressInformation.AddressType` | Extensie `zib-AddressInformation-AddressType` | Via ALG-11; codes via ALG-02. | AdresSoort NL-CM:20.5.8. De codelijst is in 2020 gewijzigd; zie V4. | ✓ |
| ALG-35 | Address: `country.extension` `ext-CodeSpecification` | `country.extension` `code-specification` | Via ALG-10. | | – |
| ALG-36 | ContactPoint: `system.extension` `ext-CodeSpecification` (TelecomType, NL-CM:20.6.5) | Extensie `zib-ContactInformation-TelecomType` op het ContactPoint zelf | De extensie verhuist van `system` naar het ContactPoint en krijgt de STU3-URL. | In zib2017 zit TelecomType op ContactPoint-niveau. | – |
| ALG-37 | ContactPoint: extensie `ext-Comment` (Toelichting, NL-CM:20.6.9) | Vervalt | | Nieuw in zib2020; geen tegenhanger in zib2017. | – |
| ALG-38 | ContactPoint: `system`, `value`, `use` | Gelijk | HL7. | | ✓ |

## Bundle

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| BUN-01 | `id`, `type`, `total`, `link` | Gelijk | HL7. | `type` is `searchset`. `total` telt alleen de entries met `search.mode` = `match`; die vervallen niet, dus `total` blijft kloppen. | ✓ |
| BUN-02 | `entry.fullUrl`, `entry.search` | Gelijk | Ongewijzigd. | Zo blijven alle referenties binnen de Bundle geldig. | ✓ |
| BUN-03 | `entry.resource` | `entry.resource` | Naar de map van het resourcetype, en bij Observation op profiel. | Zie [Profielen](#profielen). | ✓ |
| BUN-04 | `entry` met een resourcetype of profiel zonder map | Vervalt, met de hele entry | | Zonder deze regel geeft de Validator een entry zonder `resource` terug (zie de README). | ✓ (ServiceRequest) |
| BUN-05 | `entry` met ServiceRequest (`lu-OrderData`) | Vervalt | Via BUN-04. | [B10](../../../docs/beslissingen.md#b10). Referenties ernaar vervallen ook: LTR-25 en DR-03. | ✓ |

## Observation

`nl-core-LaboratoryTestResult` → `zib-LaboratoryTestResult-Observation`. Bronnen: [Zibtranslate LaboratoriumUitslag](https://github.com/Nictiz/Zibtranslate/blob/main/zib2017-2020/mapping/md/LaboratoriumUitslag.md) en `Observation4to3`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| LTR-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| LTR-02 | `identifier` | `identifier` | HL7. | | ✓ |
| LTR-03 | `status` | `status` | HL7. | ResultaatStatus en TestUitslagStatus (NL-CM:13.1.6, 13.1.31). De codes zijn in STU3 en R4 gelijk. De STU3-extensie `TestResultStatus` (codes van de zib) blijft leeg; R4 heeft die codes niet apart. | ✓ |
| LTR-04 | `category` (slice laboratoryCategory): `observation-category#laboratory` | `category` (slice LaboratoryTestResultCode): SNOMED `49581000146104` | Een category met de SNOMED-code en display `Laboratory test finding (finding)` toevoegen. De category `laboratory` blijft ook staan, met het STU3-systeem (ALG-03). | Verplicht in het STU3-profiel (1..1). MedMij zoekt erop: `Observation?category=http://snomed.info/sct\|49581000146104`. Zie V5. | ✓ |
| LTR-05 | `category` (slice resultType) | `category` (slice ResultType) | HL7. | ResultaatType, NL-CM:13.1.7. Ongewijzigd tussen de zibs. | – |
| LTR-06 | `code` | `code` | HL7. | TestCode en OnderzoekCode (NL-CM:13.1.8, 13.1.4). zib2020 beperkt TestCode tot LOINC en NHG-tabel 45; zib2017 heeft geen codelijst. Alle R4-codes zijn dus geldig in STU3. | ✓ (LOINC, NHG) |
| LTR-07 | `subject` | `subject` | HL7. | | ✓ |
| LTR-08 | `encounter` | `context` | HL7. | | – |
| LTR-09 | `effectiveDateTime`, `effectivePeriod` | `effectiveDateTime`, `effectivePeriod` | HL7. | TestDatumTijd, NL-CM:13.1.13. | ✓ (dateTime) |
| LTR-10 | `issued` | `issued` | HL7. | | – |
| LTR-11 | `performer` met functie RESP (slice responsibleLaboratory) | `performer` | De referentie gaat mee; de extensie `event-performerFunction` vervalt (ALG-16). | Het verantwoordelijke laboratorium. In zib2017 is `performer` het basisconcept Auteur (NL-CM:0.0.7), zonder onderscheid in functie. | ✓ |
| LTR-12 | `performer` met functie PPRF (slice performingHealthcareProvider, Uitvoerder::Zorgaanbieder NL-CM:13.1.35) | `performer` | Met een referentie: als LTR-11. Alleen een extensie `data-absent-reason`, zonder referentie: het hele `performer`-element vervalt. | Uitvoerder is nieuw in zib2020. Zibtranslate: "target = non-zib item". In STU3 is het verschil met het verantwoordelijke laboratorium niet meer te zien. Zie V6. | ✓ (alleen data-absent-reason) |
| LTR-13 | `performer` naar PractitionerRole | `performer` naar Practitioner, met extensie `practitionerrole-reference` | Via ALG-22. | Komt in de R4-profielen voor lab niet voor, maar FHIR staat het toe. | – |
| LTR-14 | `value[x]` | `value[x]` | HL7. | TestUitslag, NL-CM:13.1.10. | ✓ (Quantity) |
| LTR-15 | `dataAbsentReason` | `dataAbsentReason` | HL7; codes via ALG-03. | | – |
| LTR-16 | `interpretation` (slice resultFlags, InterpretatieVlaggen NL-CM:13.1.14) | `interpretation` | Alle codings uit de resultFlags samen in één CodeableConcept. `http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation` wordt `http://hl7.org/fhir/v2/0078`; SNOMED blijft. | STU3 heeft één `interpretation` (0..1), R4 meerdere. De STU3-waardelijst gebruikt v2-0078, niet v3; codes als `L`, `H` en `I` zijn gelijk. Uitzondering op ALG-02. | ✓ |
| LTR-17 | `interpretation` (slice resultInterpretation): `text` (ResultaatInterpretatie NL-CM:13.1.32) | `comment` | `Interpretatie:`, een spatie en de tekst. Komt vóór de toelichting (LTR-18). | In zib2017 delen Toelichting en ResultaatInterpretatie het element `comment`. Het label staat er altijd, ook zonder toelichting: dan blijft in STU3 te zien wat voor tekst het is. | ✓ |
| LTR-18 | `note.text` (Toelichting NL-CM:13.1.5) | `comment` | `Toelichting:`, een spatie en de tekst. Na de interpretatie, gescheiden door een lege regel. Bij meer dan één `note` krijgt elke `note` een eigen regel met label. | Afwijking van HL7: die neemt alleen de eerste `note` over en negeert LTR-17. `note.text` is in R4 markdown, `comment` in STU3 een string: opmaaktekens blijven ongewijzigd staan. In het testmateriaal staan interpretatie en toelichting samen in één Observation. | ✓ |
| LTR-19 | `method` | `method` | HL7. | Testmethode, NL-CM:13.1.9. Binding in R4 required, in STU3 extensible. | – |
| LTR-20 | `specimen` | `specimen` | HL7. | | ✓ |
| LTR-21 | `referenceRange` | `referenceRange` | HL7. | Referentie-onder- en bovengrens, NL-CM:13.1.12 en 13.1.11. | ✓ |
| LTR-22 | `hasMember` (slice laboratoryTest, NL-CM:13.1.3) | `related` met `type` = `has-member` | HL7. | | – |
| LTR-23 | `derivedFrom` | `related` met `type` = `derived-from` | HL7. | | – |
| LTR-24 | Extensie `observation-sequelTo` (GerelateerdeUitslag NL-CM:13.1.33) | `related` met `type` = `sequel-to` | De waarde van de extensie wordt `related.target`. | Afwijking van HL7: die verwacht de extensie met de URL uit 3.0 en laat de R4-extensie ongewijzigd staan. | – |
| LTR-25 | `basedOn` | Vervalt | | De ServiceRequest wordt niet geconverteerd ([B10](../../../docs/beslissingen.md#b10)); de referentie zou wijzen naar iets wat niet in de Bundle staat. STU3 `basedOn` (NL-CM:13.1.34) blijft leeg. | ✓ |
| LTR-26 | Extensie `ext-CopyIndicator` | Vervalt | | Uit Lab2zorg; geen zib-concept, geen tegenhanger in STU3. | – |
| LTR-27 | Extensie `ext-EdifactReferenceNumber` | Vervalt | | Idem. | – |
| LTR-28 | `component` (slice poctIndicator, SNOMED `405262001`) | Vervalt | | Point-of-care-indicator; geen zib-concept, geen tegenhanger in STU3. Andere `component`s: HL7. | – |
| LTR-29 | `bodySite`, `device` | `bodySite`, `device` | HL7. | STU3 beperkt `device` tot `zib-MedicalDeviceProduct`. | – |

## DiagnosticReport

`lu-LaboratoryTestResult-DiagnosticReport` → `zib-LaboratoryTestResult-DiagnosticReport`. Bron: `DiagnosticReport4to3`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| DR-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| DR-02 | `identifier` | `identifier` | HL7. | In Lab2patient de aanvraag-id (OrderId). | ✓ |
| DR-03 | `basedOn` | Vervalt | | Als LTR-25. | ✓ |
| DR-04 | `status` | `status` | HL7. | De codes zijn gelijk. De STU3-extensie `ResultStatus` blijft leeg, als bij LTR-03. | ✓ |
| DR-05 | `category` (slice laboratoryCategory): `v2-0074#LAB` | `category.coding` (slice laboratoryTestResultCode): SNOMED `4241000179101` | De SNOMED-coding met display `Laboratory report (record artifact)` toevoegen. `LAB` blijft als coding staan, met het STU3-systeem (ALG-01). | Verplicht in het STU3-profiel. MedMij zoekt erop: `DiagnosticReport?category=http://snomed.info/sct\|4241000179101`. Zie V5. | ✓ |
| DR-06 | `category` (slice resultType) | `category.coding` (slice resultType) | De coding komt in dezelfde `category` als DR-05. | STU3 heeft één `category` (0..1, in dit profiel 1..1), R4 meerdere. | – |
| DR-07 | `code` | `code` | HL7. | OnderzoekCode (PanelOrBattery), NL-CM:13.1.4. | ✓ |
| DR-08 | `subject` | `subject` | HL7. | | ✓ |
| DR-09 | `encounter` | `context` | HL7. | | – |
| DR-10 | `effectiveDateTime`, `effectivePeriod` | `effectiveDateTime`, `effectivePeriod` | HL7. | | ✓ |
| DR-11 | `issued` | `issued` | HL7. | | – |
| DR-12 | `performer` | `performer.actor` | HL7. Naar PractitionerRole: via ALG-22. | `performer.role` blijft leeg. | ✓ |
| DR-13 | `specimen` | `specimen` | HL7. | | – |
| DR-14 | `result` | `result` | HL7. | | ✓ |
| DR-15 | `conclusion` | `conclusion` | HL7. | | – |
| DR-16 | `conclusionCode`, `presentedForm` | `codedDiagnosis`, `presentedForm` | HL7. | | – |

## Specimen

`nl-core-LaboratoryTestResult.Specimen` → `zib-LaboratoryTestResult-Specimen`. Bronnen: Zibtranslate LaboratoriumUitslag en `Specimen4to3`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| SPC-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| SPC-02 | `identifier` | `identifier` | HL7. | Monsternummer, NL-CM:13.1.15. | – |
| SPC-03 | `accessionIdentifier`, `status`, `request`, `processing` | Gelijk | HL7. | | – |
| SPC-04 | `type` | `type` | HL7. | Monstermateriaal (NL-CM:13.1.16) of Microorganisme (NL-CM:13.1.22). In STU3 heeft een micro-organisme een eigen profiel, `zib-LaboratoryTestResult-Specimen-Isolate`. Zie V8. | ✓ (monstermateriaal) |
| SPC-05 | `subject` naar Patient | `subject` | HL7. | | ✓ |
| SPC-06 | `subject` naar Device (BronMonster NL-CM:13.1.29) | `subject` naar Device | De referentie blijft. | De Device zelf (`nl-core-LaboratoryTestResult.Specimen.Source`) heeft nog geen map. Zie V9. | – |
| SPC-07 | `receivedTime`, `parent` | Gelijk | HL7. | OntvangstDatumTijd, NL-CM:13.1.25. | – |
| SPC-08 | `collection.collectedDateTime` | `collection.collectedDateTime` | HL7. | AfnameDatumTijd, NL-CM:13.1.17. | ✓ |
| SPC-09 | `collection.collectedPeriod` | `collection.collectedPeriod` | HL7. | Verzamelperiode, NL-CM:13.1.24. | – |
| SPC-10 | `collection.duration` | Extensie `http://nictiz.nl/fhir/StructureDefinition/period-duration` op `collection.collectedPeriod` | Omzetten. Zonder `collectedPeriod` vervalt de duur. | Verzamelperiode, NL-CM:13.1.24. `duration` bestaat niet in STU3; HL7 laat hem zonder melding vervallen. | – |
| SPC-11 | `collection.quantity`, `collection.method`, `collection.collector` | Gelijk | HL7. | Verzamelvolume en Afnameprocedure, NL-CM:13.1.23 en 13.1.18. | – |
| SPC-12 | `collection.fastingStatus[x]`, `condition` | Vervalt | | Bestaan niet in STU3; geen zib-concepten. | – |
| SPC-13 | `collection.bodySite` (AnatomischeLocatie NL-CM:13.1.36), met de extensies voor lateraliteit en morfologie | `collection.bodySite`, met de extensies `BodySite-Qualifier` en `BodySite-Morphology` | Codes gaan mee; de extensies krijgen de STU3-URL (ALG-14, ALG-15). | In zib2020 is de locatie de zib AnatomischeLocatie; in zib2017 losse concepten (NL-CM:13.1.26 tot en met 13.1.28). Zibtranslate: "source → target". | – |
| SPC-14 | `container.extension` `specimen-sequenceNumber` (Monsternummer-extensie NL-CM:13.1.20) | `container.identifier` | De waarde wordt `container.identifier.value`. | In zib2017 is dit een identifier van de container. | – |
| SPC-15 | `container.type` en de overige `container`-elementen | Gelijk | HL7. | ContainerType, NL-CM:13.1.21. | – |
| SPC-16 | `note` | `note` | HL7. | Toelichting, NL-CM:13.1.19. In beide versies een Annotation. | ✓ |

## Patient

`nl-core-Patient` → `nl-core-patient`. Bronnen: Zibtranslate [Patient](https://github.com/Nictiz/Zibtranslate/blob/main/zib2017-2020/mapping/md/Patient.md) en `Patient4to3`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| PAT-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| PAT-02 | `identifier` (slice bsn) | `identifier` (slice BSN) | HL7. | Zelfde NamingSystem. | ✓ |
| PAT-03 | `name` | `name` | Via ALG-30 en ALG-31. | | ✓ |
| PAT-04 | `telecom`, `address` | `telecom`, `address` | Via ALG-33 tot en met ALG-38. | | – |
| PAT-05 | `gender` met extensie `ext-CodeSpecification` | `gender` met extensie `code-specification` (slice GeslachtCodelijst) | Via ALG-10; code via ALG-02. | | ✓ |
| PAT-06 | `birthDate`, `deceased[x]`, `multipleBirth[x]` | Gelijk | HL7. | | ✓ (birthDate) |
| PAT-07 | `maritalStatus`, `communication.language`, `contact.relationship` | Gelijk | HL7; codes via ALG-01 tot en met ALG-04. | | – |
| PAT-08 | Extensie `patient-nationality` | Gelijk | Zelfde URL. | | – |
| PAT-09 | `communication.extension` `patient-proficiency` en `ext-Comment` | `patient-proficiency` en `Comment` van Nictiz | Via ALG-12 en ALG-13. Extensie `ext-LanguageProficiency.CommunicationDetails` vervalt (ALG-18). | | – |
| PAT-10 | `contact.extension` `patient-relatedPerson` | Vervalt | Via ALG-18. | Verwijst naar een RelatedPerson; STU3 kent deze extensie niet. | – |
| PAT-11 | `generalPractitioner` | `generalPractitioner` | HL7. Naar PractitionerRole: via ALG-22. | | – |

## Practitioner

`nl-core-HealthProfessional-Practitioner` → `nl-core-practitioner`. Bron: Zibtranslate [Zorgverlener](https://github.com/Nictiz/Zibtranslate/blob/main/zib2017-2020/mapping/md/Zorgverlener.md).

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| PRA-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| PRA-02 | `identifier` (slices big, uzi, agb) | `identifier` (slices BIG, UZI, AGB) | HL7. | Zelfde NamingSystems. | ✓ (AGB) |
| PRA-03 | `name`, `telecom`, `address` | Gelijk | Via ALG-30 tot en met ALG-38. | Adresgegevens is in zib2020 0..*, in zib2017 0..1; FHIR staat in beide meerdere toe. | ✓ (name, telecom) |
| PRA-04 | `gender` met extensie `ext-CodeSpecification` | `gender` met extensie `code-specification` | Via ALG-10. | Geslacht (NL-CM:17.1.9) is nieuw in zib2020; in STU3 een gewoon FHIR-element. | – |
| PRA-05 | `qualification` | `qualification` | HL7. | | – |

## PractitionerRole

`nl-core-HealthProfessional-PractitionerRole` → `nl-core-practitionerrole`.

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| PRR-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| PRR-02 | `practitioner`, `organization` | Gelijk | HL7. | Zorgaanbieder, NL-CM:17.1.6. | ✓ |
| PRR-03 | `specialty` (Specialisme NL-CM:17.1.4) | `specialty` | HL7. Een coding met `urn:oid:2.16.840.1.113883.2.4.6.7` valt in de STU3-slice SpecialtyAGB, met `http://fhir.nl/fhir/NamingSystem/uzi-rolcode` in SpecialtyUZI. | STU3 staat één `specialty` toe. Alleen de specialty uit de zib-slice (NL-CM:17.1.4, max. 1) gaat mee; andere specialty's zijn geen zib-concept en vervallen (V10). | ✓ (AGB) |
| PRR-04 | `telecom` | `telecom` | Via ALG-36 tot en met ALG-38. | | ✓ |
| PRR-05 | `location` | Vervalt | | Verwijst naar een Location (`nl-core-HealthcareProvider`) die niet in de conversie zit. Zie V9. | – |

## Organization

`nl-core-HealthcareProvider-Organization` → `nl-core-organization`. Bron: Zibtranslate [Zorgaanbieder](https://github.com/Nictiz/Zibtranslate/blob/main/zib2017-2020/mapping/md/Zorgaanbieder.md).

| # | R4 | STU3 | Regel | Toelichting | Getest |
| --- | --- | --- | --- | --- | --- |
| ORG-01 | `meta.profile` | `meta.profile` | Via ALG-20. | | ✓ |
| ORG-02 | `identifier` (slices ura, agb) | `identifier` (slices URA, AGB) | HL7. | Zelfde NamingSystems. | ✓ (URA) |
| ORG-03 | `type` (slices organizationType, departmentSpecialty) | `type` (slices organizationType, departmentSpecialty) | HL7. | OrganisatieType en AfdelingSpecialisme, NL-CM:17.2.4 en 17.2.7. De codelijst OrganisatieType 2020 heeft zes codes die 2017 niet kent: A1, BRA, DIA, H1, H2, K4. De STU3-binding is required, dus een coding met een van die codes vervalt (V4). | ✓ (organizationType) |
| ORG-04 | `name` | `name` | HL7. | OrganisatieNaam, NL-CM:17.2.3. | ✓ |
| ORG-05 | `telecom`, `address` | Gelijk | Via ALG-33 tot en met ALG-38. | Adresgegevens is in zib2020 0..*, in zib2017 0..1; FHIR staat in beide meerdere toe. | ✓ |
| ORG-06 | `partOf`, `contact` | Gelijk | HL7. | | – |

## Open vragen

| # | Vraag | Regel |
| --- | --- | --- |
| V1 | ~~Welke codesystemen van HL7 komen in de praktijk voor?~~ Uitgezocht op 2026-12-10: in de R4-profielen en basisbindingen voor deze resources alleen `observation-category`, `data-absent-reason` en `referencerange-meaning` buiten v2 en v3. Vaste lijst in ALG-03; een ander systeem valt op in poort 3. | ALG-03 |
| V2 | ~~Laten we onbekende extensies vervallen?~~ Uitgezocht op 2026-12-10: ja. Alle extensies die de R4-profielen voor deze resources noemen, hebben een eigen regel; ALG-18 vangt alleen het onverwachte op. Een R4-URL is voor een STU3-ontvanger niet op te lossen. Poort 4 (dekking) meldt elke extensie in de invoer zonder regel, zodat niets stil verdwijnt. | ALG-18 |
| V3 | ~~Klopt de omzetting naar Practitioner plus extensie?~~ Uitgezocht op 2026-12-10: ja, `practitionerrole-reference` is de extensie van Nictiz hiervoor (context Reference). In de R4-labprofielen wijst `Observation.performer` alleen naar Organization; het speelt bij `DiagnosticReport.performer` en `Patient.generalPractitioner`. Zonder Practitioner bevat de Reference alleen de extensie en `display`. | ALG-22 |
| V4 | ~~Komen er R4-codes voor die 2017 niet kent?~~ Uitgezocht op 2026-12-10: AdresSoort heeft dezelfde codes, alleen het systeem verschilt (ALG-02). OrganisatieType heeft zes nieuwe codes; die vervallen, zie ORG-03. | ALG-34, ORG-03 |
| V5 | ~~Welke display, en blijven `laboratory` en `LAB` staan?~~ Uitgezocht op 2026-12-10: de displays uit de STU3-profielen (`defaultValue`) en de voorbeelden van Nictiz. `laboratory` en `LAB` blijven: de slicing is open, dus het mag, en er gaat niets verloren. | LTR-04, DR-05 |
| V6 | Uitvoerder (PPRF) en verantwoordelijk laboratorium (RESP) komen in STU3 allebei in `performer` en zijn dan niet te onderscheiden. Is dat acceptabel, of nemen we alleen het verantwoordelijke laboratorium mee? **Ligt bij Jasper.** STU3 definieert `performer` als "Who was responsible for asserting the observed value", dus RESP. | LTR-11, LTR-12 |
| V7 | ~~ResultaatInterpretatie en Toelichting komen samen in één `comment`. In welke volgorde, en met welk scheidingsteken of label?~~ Besloten op 2026-11-18: eerst `Interpretatie:`, dan `Toelichting:`, gescheiden door een lege regel, altijd met label. Markdown is niet mogelijk; `comment` is in STU3 een string. | LTR-17, LTR-18 |
| V8 | Moet een Specimen met een micro-organisme het STU3-profiel `zib-LaboratoryTestResult-Specimen-Isolate` krijgen? Uitgezocht: ja, de structuur is in beide versies gelijk (aparte Specimen met `parent`). Herkennen of `type` een micro-organisme is, vraagt een terminologieserver of een vaste lijst. **Ligt bij Jasper:** valt microbiologie in de eerste slice? | SPC-04 |
| V9 | Device (BronMonster) en Location komen in het testmateriaal niet voor. Uitgezocht: STU3 kan beide opnemen (`zib-MedicalDeviceProduct` als `Specimen.subject`, `PractitionerRole.location`). **Ligt bij Jasper:** samen met V8 een vraag over de scope van de eerste slice. | SPC-06, PRR-05 |
| V10 | ~~Wat doen we bij meer dan één `specialty`?~~ Uitgezocht op 2026-12-10: het R4-profiel heeft één zib-slice (NL-CM:17.1.4, max. 1); alleen die gaat mee, zie PRR-03. | PRR-03 |
