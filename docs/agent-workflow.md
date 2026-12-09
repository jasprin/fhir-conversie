# Agent-workflow voor mappings

Hoe AI-agents zelfstandig aan de mappings in deze repository werken, en waar een mens beslist. Zie [B11](beslissingen.md#b11).

> **Status:** voorstel. Nog niets van deze workflow is gebouwd.

Agents werken zelfstandig aan mappingdocumenten en FML-maps, maar alleen via pull requests die een vaste CI-poort moeten passeren. Een mens beslist over betekenis en over elke merge. De workflow is versie-agnostisch: hij werkt voor elke conversierichting in `conversies/<bron>-<doel>/` ([B02](beslissingen.md#b02)). Welke FHIR-versies, profielen en bestaande maps een richting gebruikt, staat in die richting zelf, niet in de workflow.

De aanpak volgt de acht onderdelen van het [Intent Engineering Framework](https://www.productcompass.pm/p/intent-engineering-framework-for-ai-agents): strategie, doel, uitkomsten, gezondheidsmetrics, context, constraints, beslisrechten en stopregels. De kern daarvan: belangrijke regels worden afgedwongen in de omgeving, niet alleen in een prompt. Daarom doet de CI het harde werk en sturen de prompts alleen.

Vijf keuzes dragen de workflow:

1. **Een richting is configuratie.** Agents, poorten en beslisrechten zijn voor alle richtingen gelijk.
2. **Het mappingdocument is het contract.** Per map beschrijft een document de genummerde regels ([B08](beslissingen.md#b08)). Mensen beoordelen het document; agents schrijven daaruit de FML.
3. **Niets verdwijnt stil.** Een dekkingscontrole eist dat elk gevuld bronelement is gemapt of met goedkeuring is weggelaten.
4. **Wie de map schrijft, schrijft niet de test.** Verwachte uitvoer en CI-configuratie vallen onder een verplichte menselijke review.
5. **Autonomie volgt het risico.** Structurele 1-op-1-mappings mogen zelfstandig; codes, waarden en weglatingen gaan eerst als voorstel naar een mens.

## Strategie, doel en uitkomsten

**Strategie.** Gegevens moeten worden omgezet tussen FHIR-versies en profielsets, zoals voor de MedMij-pilot met laboratoriumuitslagen. De converter moet herbruikbaar zijn, op open standaarden draaien en zonder maatwerkapplicatie te beheren zijn. Bij een afweging gaat het in deze volgorde: juistheid zonder ongemerkt informatieverlies, dan herleidbaarheid, dan herbruikbaarheid, dan snelheid.

**Doel.** Agents bouwen en onderhouden FML-maps die berichten getrouw omzetten van de bron- naar de doelprofielen van een richting. Mensen schrijven geen FML meer per regel, maar houden de semantische keuzes in handen.

**Gewenste uitkomsten.** Elke uitkomst is te controleren zonder dat de agent zelf rapporteert dat het gelukt is.

1. Alle testberichten in `input/` worden omgezet en de uitvoer valideert zonder fouten tegen de doelprofielen.
2. Elk gevuld element in de invoer is gemapt of staat in het mappingdocument als goedgekeurde weglating. De dekking is 100%.
3. Elke regel in de FML verwijst naar een regelnummer in het mappingdocument ([B08](beslissingen.md#b08)), en elke regel noemt zijn bron, zoals een profieldefinitie, [Zibtranslate](https://github.com/Nictiz/Zibtranslate) of de basisconversie van HL7 ([B07](beslissingen.md#b07)).
4. De uitvoer komt overeen met `expected/`. Welke waarden kritiek zijn, legt elke richting vast; voor labuitslagen bijvoorbeeld code, waarde, eenheid, referentiewaarden en tijdstip.

## Gezondheidsmetrics en context

Gezondheidsmetrics voorkomen dat agents de uitkomsten halen op een manier die iets anders kapotmaakt. De CI rapporteert ze per pull request.

- Het aantal validatorwaarschuwingen stijgt niet ten opzichte van main.
- Het aantal weggelaten elementen stijgt niet zonder menselijke goedkeuring.
- Tests die eerder groen waren, blijven groen, ook na een nieuwe Validator-release ([B04](beslissingen.md#b04)).
- De maps blijven eenvoudig: terugkerende regels staan in `maps/datatypes/` en niet gekopieerd per resource.
- Pull requests blijven klein genoeg om in één keer te beoordelen, bij voorkeur één map of één groep regels.

**Systeemcontext.** De agents draaien lokaal in Claude Code op deze repository, met GitHub Issues als werkvoorraad. De CI (`.github/workflows/`) gebruikt de scripts in `scripts/` om te bouwen, om te zetten en te valideren. De conversie zelf gebruikt geen terminologieserver ([B06](beslissingen.md#b06)). Jasper is eigenaar en beslist, of wijst een reviewer aan.

**Domeincontext per richting.** Een richting kan eigen domeinprincipes hebben, in `conversies/<richting>/INTENT.md`, die de reviewer-agent toetst. Voor LaboratoryResults bijvoorbeeld: de converter interpreteert niets en voegt niets toe (MDR-grens), en liever geen code dan een incorrecte code (REUSE-LAB).

## Constraints

Sturende constraints beïnvloeden het redeneren; harde constraints dwingt de omgeving af. Alles wat mis mag gaan, staat bij sturend. Alles wat niet mis mag gaan, staat bij hard.

**Sturend (in `CLAUDE.md` en de agentinstructies)**

- Schrijf de eenvoudigste FML die de regel uitvoert, en hergebruik de datatype-maps en de basisconversie.
- Noem bij elke keuze de bron.
- Twijfel je over betekenis, zet de regel dan op voorstel en bouw niet verder.
- Houd een pull request bij één onderwerp.

**Hard (afgedwongen in GitHub, Claude Code en de CI)**

| Constraint | Hoe afgedwongen |
| --- | --- |
| Agents mergen nooit naar main | Branch protection, verplichte menselijke approval |
| Agents passen niet zelf `expected/`, `bron/`, CI of scripts aan | CODEOWNERS met verplichte review door Jasper; lokaal een deny-regel in `.claude/settings.json` |
| Alleen FML en ConceptMaps, geen eigen code in de conversie | CI-check op toegestane paden en bestandstypen |
| Geen echte patiëntgegevens | Alleen synthetische testdata ([B09](beslissingen.md#b09)) |
| Geen verzonnen codevertalingen | Een wijziging in een ConceptMap krijgt automatisch het label `besluit-nodig` en blokkeert merge zonder akkoord |
| Geen toegevoegde interpretatie | Dekkingscontrole meldt elk element in de uitvoer zonder bron in de invoer als fout |
| Elke pull request passeert alle poorten | Verplichte status checks (zie [Kwaliteitspoorten](#kwaliteitspoorten)) |

Wat de workflow toevoegt aan de [indeling](../README.md#repository-indeling):

```text
CLAUDE.md                    werkinstructies voor agents (sturende constraints)
.claude/agents/              één subagent per rol
.claude/settings.json        deny-regels voor expected/, bron/, scripts/ en .github/
.github/CODEOWNERS           verplichte menselijke review op dezelfde paden
conversies/<richting>/
  INTENT.md                  domeinprincipes en kritieke waarden van deze richting
```

## Beslisrechten en escalatie

Hoe meer een wijziging de betekenis van een gegeven raakt, hoe minder een agent zelf mag.

| Zone | Wat de agent mag | Voorbeelden |
| --- | --- | --- |
| Volledige autonomie | Zelf doen, pull request openen | Regels die de basisconversie volgen; 1-op-1-mappings met gelijke betekenis (id, meta, identifiers, namen, adressen); profiel-URL's; regels verplaatsen naar een datatype-map met groene tests; syntactische validatorfouten oplossen; documentatie |
| Begeleide autonomie | Zelf doen, met label in de pull request en vermelding in het mappingdocument | Hernoemde extensies waarvan de beheerder van de profielen de overgang documenteert; keuze tussen twee doelelementen met dezelfde betekenis; nieuwe afgeleide testberichten in `input/` |
| Eerst voorstel | Regel op voorstel zetten, wachten op akkoord, dan bouwen | Codevertalingen; een element of resource weglaten; elementen splitsen of samenvoegen; kardinaliteit verkleinen; standaardwaarden; alles rond de kritieke waarden uit `INTENT.md`; wijziging van `expected/` |
| Alleen mens | Agent adviseert hooguit | Merge naar main en release; uitrol van de converter; een nieuwe richting of gegevensdienst starten; nieuwe beslissingen in `beslissingen.md` vaststellen; afstemming met de beheerders van de profielen; gebruik van echte data |

**Escalatie verloopt via GitHub.** Een agent die een voorstel nodig heeft, zet de regel in het mappingdocument op status *voorstel*, opent een pull request met het label `besluit-nodig` en beschrijft de opties met zijn aanbeveling. Jasper kiest in de review. Een keuze die verder reikt dan één regel komt als beslissing in [beslissingen.md](beslissingen.md), zodat een volgende agent dezelfde vraag niet opnieuw stelt.

Na elke iteratie kijken we welke voorstellen steeds zonder wijziging worden goedgekeurd. Die categorie kan een zone omhoog. Fouten die een agent herhaaldelijk maakt, worden een harde constraint.

## Agentrollen en werkstroom

Vier agents met elk een eigen taak en eigen instructies. Zo controleert de ene agent het werk van de andere, en beoordeelt geen agent zijn eigen werk.

| Rol | Taak | Mag niet |
| --- | --- | --- |
| Analist | Vergelijkt bron- en doelprofielen met Zibtranslate, releasenotes en de basisconversie; schrijft en wijzigt regels in het mappingdocument, met bron en zekerheid | FML schrijven |
| Mapper | Schrijft FML uit goedgekeurde regels, met regelnummers in het commentaar; lost CI-fouten op | Regels met status voorstel bouwen; tests aanpassen |
| Testdata | Leidt testberichten af voor regels die het bronmateriaal niet dekt ([B09](beslissingen.md#b09)); stelt wijzigingen in `expected/` voor | Maps aanpassen; `expected/` zonder review wijzigen |
| Reviewer | Toetst de pull request aan deze workflow en `INTENT.md`: herleidbaarheid, geen verzonnen semantiek, eenvoud | Goedkeuren of mergen |

Elke rol is een subagent in `.claude/agents/`. Er komt geen eigen orkestratie-applicatie: GitHub Issues is de werkvoorraad, labels geven de status aan en de CI is de scheidsrechter.

```mermaid
flowchart LR
    I[Issue uit de backlog] --> A[Analist: mappingdocument]
    A --> D{Raakt het de betekenis?}
    D -- ja --> M1[Mens keurt voorstel]
    M1 -- akkoord --> P[Mapper: FML]
    D -- nee --> P
    T[Testdata: testberichten] --> C[CI-poorten 1 tot 5]
    P --> C
    C -- faalt, max 3 pogingen --> P
    C -- groen --> R[Reviewer-agent]
    R --> M2[Mens reviewt en merget]
```

Faalt de CI drie keer op hetzelfde issue, dan stopt de mapper en meldt het in het issue.

## Kwaliteitspoorten

Een pull request is pas klaar voor menselijke review als alle zes poorten groen zijn. Poort 1 tot en met 5 zijn verplichte status checks; poort 6 is de review.

| Poort | Controle | Faalt bij |
| --- | --- | --- |
| 1. Compileren | Alle maps compileren; aparte check dat er voor elke map uitvoer is | Compileerfout of ontbrekend uitvoerbestand (de Validator meldt ook dan "Successfully compiled") |
| 2. Omzetten | Elk bericht in `input/` wordt omgezet | Geen uitvoer; entry zonder `resource`; ander aantal entries dan verwacht; gewijzigde id's of `fullUrl`'s |
| 3. Valideren | Uitvoer valideren tegen de doelprofielen | Elke fout; meer waarschuwingen dan op main |
| 4. Dekking | Elk gevuld pad in de invoer vergelijken met het mappingdocument en de uitvoer | Bronelement zonder regel of zonder uitvoer; doelelement zonder bron |
| 5. Uitvoer en regressie | Uitvoer vergelijken met `expected/`; diff in de pull request | Afwijking van `expected/`; eerder groene test die faalt |
| 6. Review | Reviewer-agent, daarna mens | Blokkerende opmerking; geen menselijke approval |

Voor poort 5 kunnen later FHIRPath-asserties per regel bijkomen, als `expected/` te grof blijkt. Dat is ook een open standaard.

## Stopregels

Beslisrechten zeggen wat een agent mag. Stopregels zeggen wanneer hij ophoudt.

- **Stoppen:** dezelfde poort faalt drie pogingen achter elkaar op hetzelfde issue; twee constraints spreken elkaar tegen, bijvoorbeeld een verplicht doelelement zonder bron in de invoer; de Validator gedraagt zich onvoorspelbaar. De agent laat de branch staan en schrijft in het issue wat hij probeerde.
- **Escaleren:** elke wijziging in de zone eerst voorstel; profielen of documentatie van de beheerder spreken elkaar tegen of ontbreken; de agent moet tests, CI of scripts aanpassen om verder te komen; het werk valt buiten het issue.
- **Klaar:** poort 1 tot en met 5 zijn groen, de dekking voor het issue is 100%, de reviewer-agent heeft geen blokkerende opmerkingen en de pull request staat klaar voor menselijke review.

## Hergebruik van bestaande mappings

Agents beginnen een richting niet bij nul. De analist zoekt eerst wat er al is en legt dat vast in het mappingdocument van de richting.

| Laag | Wat erin zit | Herkomst |
| --- | --- | --- |
| Basisconversie | Verschillen tussen FHIR-versies in het basismodel | De maps van HL7 als referentie ([B07](beslissingen.md#b07)) |
| Profiel | Profielen, extensies, codes en kardinaliteit | Eigen maps per profiel, uit het mappingdocument; inhoudelijke verschillen uit translatietabellen zoals Zibtranslate |
| Terminologie | Codevertalingen | ConceptMaps van de beheerder van de profielen, meegeladen met de maps ([B06](beslissingen.md#b06)); eigen vertalingen alleen via eerst voorstel |

Als bron- en doelprofielen naar hetzelfde logische model verwijzen, bijvoorbeeld via mappings in de ElementDefinitions, kan de analist daarop koppelen en zo een eerste versie van het mappingdocument maken. Mensen beoordelen dan vooral de afwijkingen.

## Iteratiestappen

We beginnen strak en geven agents meer ruimte naarmate de poorten bewijzen dat ze werken. Elke stap eindigt met een korte evaluatie: welke voorstellen kunnen een zone omhoog, en welke agentfouten worden een harde constraint.

1. **Fundament.** `CLAUDE.md`, de subagents, `.claude/settings.json`, CODEOWNERS, branch protection en de CI met poort 1 tot en met 5. Dit bouwen we samen; Jasper keurt alles.
2. **Eerste slice.** R4 → STU3, LaboratoryResults, te beginnen met één map. Alles behalve documentatie valt in de zone eerst voorstel.
3. **Eerste gegevensdienst afmaken.** De overige maps en de Bundle-map. Categorieën die in stap 2 steeds ongewijzigd zijn goedgekeurd, krijgen begeleide autonomie.
4. **Randgevallen en terminologie.** ConceptMaps en afgeleide testberichten. Foutanalyse op de gelogde agentsessies.
5. **Tweede richting als toets.** Een andere richting toevoegen zonder iets buiten `conversies/` te wijzigen. Lukt dat, dan is de workflow echt versie-agnostisch.
6. **Doorlopend werk.** Een lokale Claude Code-sessie pakt zelf issues uit de backlog en draait de rollen na elkaar. Jasper beoordeelt de pull requests in een vaste batch per week.
