# Architektur — Open IAM HR WORKS Adapter

**Status:** Draft (abgeleitete Entwurfssicht). **Letzte Änderung:** 2026-12-05.

**Rolle:** Sicht-Stratum — *keine* eigenen Anforderungen, derivativ. Regeln:
Baseline-Regelwerk `modul-03-spec.md` §Ziel-Form: Architektur-Sicht.

<!--
**Hard Rule:** Diese Datei enthält *keine* Wellen, Slices, Commit-Hashes
oder Closure-Daten, **keine ADR-Bezüge** — die Sicht steht im
Stabilitäts-Rang über der ADR — und **keine Historie**: `Letzte Änderung`
oben ist ein Frische-Marker, kein Protokoll. Die zeitliche Schicht lebt in
`docs/plan/planning/in-progress/roadmap.md` und den späteren Closure-Notizen.
Baseline-Regelwerk `modul-03-spec.md` §Ziel-Form: Architektur-Sicht.

-->

---

## 1. Komponenten-Übersicht

<!--
Regeln dieser Sektion: **Hier werden die `ARC-*` für Komponenten vergeben** —
eine Zeile je Kasten des Diagramms, damit es *eine* Stelle gibt. Die Kennung
ist eine Adresse, damit ein Slice sagen kann, welche Komponente er
berührt; sie ist **keine** Anforderung. Gezählt wird fortlaufend je Datei —
§3 setzt die Reihe fort, statt neu zu beginnen (Baseline-Regelwerk
`grundlagen-source-precedence.md` §ID-Schema als Klammer, §Vergabe).
-->

```mermaid
flowchart TB
    Source[ARC-001 IdentitySource-Adapter]
    Binding[ARC-002 Bindungsauflösung]
    Client[ARC-003 REST-Client]
    Reader[ARC-004 Bestandsabruf]
    Projection[ARC-005 Feldprojektion und Aktenprüfung]
    Snapshot[ARC-006 Snapshot-Aufbereitung]
    Types[ARC-007 Interne Datentypen]
    Source --> Binding
    Source --> Reader
    Source --> Projection
    Source --> Snapshot
    Reader --> Client
    Binding --> Types
    Client --> Types
    Reader --> Types
    Projection --> Types
    Snapshot --> Types
```

| ID        | Komponente                      | Rolle                                                    |
| --------- | ------------------------------- | -------------------------------------------------------- |
| `ARC-001` | IdentitySource-Adapter          | Öffentlicher Port, Ablaufkoordination und Vertragsfehler |
| `ARC-002` | Bindungsauflösung               | Basisadresse und Geheimnisreferenz je Bindung auflösen   |
| `ARC-003` | REST-Client                     | HTTPS, Authentifizierung, JSON, Zeit- und Antwortlimits  |
| `ARC-004` | Bestandsabruf                   | Pagination, Bestandsprüfung und Abrufgrenzen             |
| `ARC-005` | Feldprojektion und Aktenprüfung | Feldkatalog, Kennung, Stichtag und fachliche Defekte     |
| `ARC-006` | Snapshot-Aufbereitung           | Ordnung, Positionen, Digest und vollständiger Snapshot   |
| `ARC-007` | Interne Datentypen              | Bindungs-, Transport- und Verarbeitungsdaten             |

Die Komponenten sind logische Verantwortlichkeiten innerhalb einer Bibliothek, keine eigenständigen Dienste.
Der öffentliche Quellvertrag wird nicht dupliziert. Mapping, Freigaben und Lebenszyklus liegen in Open IAM.
Die Komposition und Registrierung erfolgen durch die einbindende Anwendung.

## 2. Schichten und Constraints

<!--
Regeln dieser Sektion: Welche ADR eine Layering-Regel verbindlich macht,
deklariert die ADR aufwärts in ihrem `Schärft:`-Feld — kein ADR-Bezug in dieser
Sicht (Baseline-Regelwerk `grundlagen-referenz-richtung.md` §Referenz-Richtung (SDP)).

Eine Schicht ist eine *Gruppierung* über Komponenten, keine eigene Sache:
Fällt sie mit einer Komponente zusammen, nennt die Zeile deren `ARC-*` aus §1;
umfasst sie mehrere, bleibt die Spalte leer und die Constraint gilt für alle.
-->

| Komponente(n) | Schicht    | Verantwortlichkeit      | Darf importieren  | Darf NICHT importieren                            |
| ------------- | ---------- | ----------------------- | ----------------- | ------------------------------------------------- |
| `ARC-007`     | Types      | Interne Daten           | —                 | Andere interne Komponenten                        |
| `ARC-002`     | Binding    | Bindung und Geheimnisse | Types             | Source, Reader, Projection, Snapshot, Client      |
| `ARC-003`     | Transport  | HTTP und JSON           | Types             | Source, Reader, Projection, Snapshot, Binding     |
| `ARC-004`     | Retrieval  | Vollständiger Abruf     | Types, Transport  | Source, Binding, Projection, Snapshot             |
| `ARC-005`     | Projection | Fachliche Projektion    | Types             | Source, Binding, Transport, Retrieval, Snapshot   |
| `ARC-006`     | Snapshot   | Ausgabeaufbereitung     | Types             | Source, Binding, Transport, Retrieval, Projection |
| `ARC-001`     | Adapter    | Koordination            | Alle vorgenannten | Interne Implementierung des Open-IAM-Kerns        |

Die Tabelle beschreibt interne Abhängigkeiten. Öffentliche Open-IAM-Vertragstypen dürfen dort verwendet werden,
wo sie zur Erfüllung des Quellvertrags erforderlich sind. Der REST-Client erhält aufgelöste Bindungsdaten als Eingabe.
Projection und Snapshot führen keine Netzwerkzugriffe aus. fieldKeys wird ohne Netzwerkzugriff ausgewertet.
Die logische Zerlegung ist ein Architekturentwurf; konkrete Packages und Bibliotheken sind noch nicht festgelegt.

## 3. Externe Abhängigkeiten

<!--
Regeln dieser Sektion: Auch die Schnittstelle zu einem externen System trägt
eine `ARC-*` — die Kennung benennt den *Berührungspunkt*, nicht das fremde
System (Baseline-Regelwerk `grundlagen-source-precedence.md` §ID-Schema als Klammer).
-->

| ID        | System           | Rolle                                                | Substituierbarkeit                       |
| --------- | ---------------- | ---------------------------------------------------- | ---------------------------------------- |
| `ARC-008` | Open IAM         | Öffentlicher IdentitySource-Vertrag                  | Nur kompatible Vertragsversion           |
| `ARC-009` | Open IAM         | Öffentlicher Geheimniszugriff                        | Durch Betreiberkomposition gemäß Vertrag |
| `ARC-010` | HR WORKS-API     | REST-Lesezugriff auf Personen und Organisationsdaten | Mandant; HTTP-Testdouble                 |
| `ARC-011` | Open-IAM-Testkit | Port-Contract-Prüfung                                | Nur kompatible Testkit-Version           |

HR WORKS ist ein externer SaaS-Dienst. Der Adapter nutzt keine proprietären Implementierungsbibliotheken.
Containerbasierte HTTP-Testdoubles ermöglichen lokale Tests; ein autorisierter SaaS-Testmandant ist für die
Produktabnahme erforderlich. Die Vertragsversionen bleiben gemäß Spezifikation offen.

## 4. Sequenz-Diagramme

### Use-Case: LH-FA-01 bis LH-FA-08 — Vollständiger Quellabruf

```mermaid
sequenceDiagram
    participant IAM as Open IAM
    participant S as ARC-001 Adapter
    participant B as ARC-002 Binding
    participant K as ARC-009 Geheimniszugriff
    participant R as ARC-004 Abruf
    participant C as ARC-003 REST-Client
    participant F as ARC-010 HR WORKS-API
    participant P as ARC-005 Projektion
    participant D as ARC-006 Snapshot
    IAM->>S: open(tenantId, binding, request)
    S->>B: Bindung auflösen
    B->>K: Geheimnis beziehen
    K-->>B: Zugangsdaten
    B-->>S: Aufgelöste Bindung
    S->>P: Angeforderte Spalten prüfen
    S->>R: Bestand abrufen
    R->>C: Token beziehen
    C->>F: POST /v2/authentication
    F-->>C: Zugriffstoken
    loop Bis bestätigtes Bestandsende
        R->>C: Stammdatenseite lesen
        C->>F: GET /v2/persons/master-data
        F-->>C: JSON-Seite
        C-->>R: Geprüfte Antwort
    end
    R-->>S: Vollständig geprüfter Bestand
    S->>P: Kennungen, Felder, Stichtag und Defekte prüfen
    P-->>S: Aufbereitete Datensätze
    S->>D: Snapshot bilden
    D-->>S: Vollständiger Snapshot mit Digest
    S-->>IAM: SourceSnapshot
```

### Use-Case: LH-FA-09 und LH-FA-10 — Abruffehler

```mermaid
sequenceDiagram
    participant IAM as Open IAM
    participant S as ARC-001 Adapter
    participant R as ARC-004 Abruf
    participant C as ARC-003 REST-Client
    participant F as ARC-010 HR WORKS-API
    IAM->>S: open(tenantId, binding, request)
    S->>R: Bestand abrufen
    R->>C: Seite lesen
    C->>F: GET /v2/persons/master-data
    F-->>C: Fehler oder ungültige Antwort
    Note over C: Begrenzte Retries nur gemäß Spezifikation
    C-->>R: Nicht behebbarer Abruffehler
    R-->>S: Gesamtabruf fehlgeschlagen
    S-->>IAM: Vertragsfehler, kein Snapshot
```

Fachliche Defekte werden dagegen gemäß Quellvertrag im Datensatz gekennzeichnet. Die Diagramme zeigen keine
fachlichen Schreiboperationen und keine Lebenszyklusentscheidung des Adapters.

## 5. Fehlermodelle und Resilienz

| Fehlerquelle                       | Behandlung-Schicht    | Logging                                   |
| ---------------------------------- | --------------------- | ----------------------------------------- |
| Fehlende Bindung oder Zugangsdaten | Binding / Adapter     | Bereinigter Fehlercode                    |
| TLS, Timeout, HTTP-Zugriffsfehler  | Transport / Adapter   | Fehlercode, Status falls vorhanden        |
| Temporärer HTTP-Fehler             | Transport             | Begrenzte Retries, Laufzeit               |
| Ungültiges JSON                    | Transport             | SOURCE_FORMAT_INVALID                     |
| Unvollständige Seiten, Duplikate   | Retrieval             | Fehlercode, aggregierte Anzahl            |
| Ressourcenlimit                    | Transport / Retrieval | SOURCE_LIMIT_EXCEEDED                     |
| Fehlende angeforderte Spalte       | Projection / Adapter  | SOURCE_COLUMN_MISSING                     |
| Fachlicher Defekt                  | Projection            | Aggregierte Diagnose, keine Personalwerte |
| Fehler der Snapshot-Bildung        | Snapshot / Adapter    | Bereinigter Vertragsfehler                |

Die Zuordnung der Fehlercodes folgt der Spezifikation und dem noch zu bestätigenden Kernvertrag.
Bei einem nicht behebbaren Abruffehler wird kein Teilbestand veröffentlicht. Seitenbasierte Pagination bietet keine
transaktionale Isolation; erkennbare Inkonsistenzen führen zum Abbruch. Die Grenzen der Erkennbarkeit bleiben offen.
Zeitbudgets und Größenlimits gelten für den jeweiligen Abruf; konkrete offene Grenzwerte stehen in der Spezifikation.
Diagnose und Tracing verwenden ausschließlich die dort zugelassenen Felder.

## 6. Vertrauensgrenzen und Datenflüsse

<!--
Regeln dieser Sektion: Eine Vertrauensgrenze liegt dort, wo Daten oder Steuerung
von außen nach innen kreuzen. Sie sitzt an einer Schnittstelle und trägt deren
`ARC-*` aus §1 oder §3 — **keine neuen Kennungen**; ein Datenfluss ohne eigene
Schnittstelle steht bei den `ARC-*` seiner Endpunkte. **Keine Bedrohungen, kein
Minderungsstand**: Ihr Ausgang steht als `LH-*` mit Prüfung, als ADR oder als
Slice in `open/` (Baseline-Regelwerk `modul-04-adrs.md` §Bedrohung, Grenze,
Ausgang; `modul-03-spec.md` §Ziel-Form: Architektur-Sicht).
-->

| Grenze    | Außen            | Innen   | Was kreuzt                                                   |
| --------- | ---------------- | ------- | ------------------------------------------------------------ |
| `ARC-008` | Open IAM         | ARC-001 | Mandant, Bindung, Request; Snapshot oder Vertragsfehler      |
| `ARC-009` | Geheimniszugriff | ARC-002 | Geheimnisreferenz; Access Key und Secret Access Key          |
| `ARC-010` | HR WORKS-API     | ARC-003 | HTTPS-POST zur Authentifizierung, GET und JSON-Personaldaten |
| `ARC-011` | Open-IAM-Testkit | ARC-001 | Synthetische Vertragsprüfdaten und Testergebnisse            |

Interne Datenflüsse:

| Endpunkte                             | Daten                                                  |
| ------------------------------------- | ------------------------------------------------------ |
| ARC-002 → ARC-001 → ARC-004 → ARC-003 | Aufgelöste Bindung und Zugangsdaten                    |
| ARC-003 → ARC-004 → ARC-001           | Geprüfte Seiten und vollständiger Bestand              |
| ARC-001 → ARC-005 → ARC-001           | Angeforderte Felder, Stichtag, aufbereitete Datensätze |
| ARC-001 → ARC-006 → ARC-001           | Datensätze, Spalten, Positionen und Digest             |

Bindungsdaten und HTTP-Zustand sind mandantengebunden. Geheimnisse werden nicht Bestandteil des Snapshots.
Die Personalwerte verbleiben im Abruf- und Verarbeitungspfad; Diagnoseausgaben enthalten keine Personalwerte.
Die Sicht beschreibt die Schnittstellen, nicht einen bereits nachgewiesenen Sicherheits- oder Abnahmestand.
