# Architektur — <Projektname>

**Status:** Aktiv. **Letzte Änderung:** YYYY-MM-DD.

**Rolle:** Sicht-Stratum — *keine* eigenen Anforderungen, derivativ. Regeln:
Baseline-Regelwerk `modul-03-spec.md` §Ziel-Form: Architektur-Sicht.

**Hard Rule:** Diese Datei enthält *keine* Wellen, Slices, Commit-Hashes
oder Closure-Daten, **keine ADR-Bezüge** — die Sicht steht im
Stabilitäts-Rang über der ADR — und **keine Historie**: `Letzte Änderung`
oben ist ein Frische-Marker, kein Protokoll. Die zeitliche Schicht lebt in
`docs/plan/planning/in-progress/roadmap.md` und den späteren Closure-Notizen.
Baseline-Regelwerk `modul-03-spec.md` §Ziel-Form: Architektur-Sicht.

---

## 1. Komponenten-Übersicht

Regeln dieser Sektion: **Hier werden die `ARC-*` für Komponenten vergeben** —
eine Zeile je Kasten des Diagramms, damit es *eine* Stelle gibt. Die Kennung
ist eine Adresse, damit ein Slice sagen kann, welche Komponente er
berührt; sie ist **keine** Anforderung. Gezählt wird fortlaufend je Datei —
§3 setzt die Reihe fort, statt neu zu beginnen (Baseline-Regelwerk
`grundlagen-source-precedence.md` §ID-Schema als Klammer, §Vergabe).



```mermaid
flowchart TB
    UI[UI / API-Layer]
    Runtime[Runtime / Bootstrap]
    Service[Service-Layer]
    Repo[Repository-Layer]
    Config[Config-Layer]
    Types[Types / Domain]

    UI --> Service
    Runtime --> Service
    Service --> Repo
    Service --> Types
    Repo --> Config
    Repo --> Types
    Config --> Types
```

| ID | Komponente | Rolle |
|---|---|---|
| `ARC-001` | Types / Domain | <…> |
| `ARC-002` | Config-Layer | <…> |
| `ARC-003` | Repository-Layer | <…> |
| `ARC-004` | Service-Layer | <…> |
| `ARC-005` | Runtime / Bootstrap | <…> |
| `ARC-006` | UI / API-Layer | <…> |

## 2. Schichten und Constraints

Regeln dieser Sektion: Welche ADR eine Layering-Regel verbindlich macht,
deklariert die ADR aufwärts in ihrem `Schärft:`-Feld — kein ADR-Bezug in dieser
Sicht (Baseline-Regelwerk `grundlagen-referenz-richtung.md` §Referenz-Richtung (SDP)).



Eine Schicht ist eine *Gruppierung* über Komponenten, keine eigene Sache:
Fällt sie mit einer Komponente zusammen, nennt die Zeile deren `ARC-*` aus §1;
umfasst sie mehrere, bleibt die Spalte leer und die Constraint gilt für alle.

| Komponente(n) | Schicht | Verantwortlichkeit | Darf importieren | Darf NICHT importieren |
|---|---|---|---|---|
| `ARC-001` | Types | Domain-Modell, Pure | — | alles andere |
| `ARC-002` | Config | Konfiguration laden/validieren | Types | Service, Runtime, UI |
| `ARC-003` | Repo | Datenzugriff | Types, Config | Service, Runtime, UI |
| `ARC-004` | Service | Geschäftslogik | Types, Config, Repo | Runtime, UI |
| `ARC-005` | Runtime | Bootstrap, DI | alles oben | — |
| `ARC-006` | UI | API / CLI / GUI | alles oben außer Repo | Repo direkt |

## 3. Externe Abhängigkeiten

Regeln dieser Sektion: Auch die Schnittstelle zu einem externen System trägt
eine `ARC-*` — die Kennung benennt den *Berührungspunkt*, nicht das fremde
System (Baseline-Regelwerk `grundlagen-source-precedence.md` §ID-Schema als Klammer).



| ID | System | Rolle | Substituierbarkeit |
|---|---|---|---|
| `ARC-007` | <…> | <…> | <…> |

## 4. Sequenz-Diagramme



### Use-Case: <LH-FA-NN — Titel>

```mermaid
sequenceDiagram
    participant UI
    participant Service
    participant Repo
    UI->>Service: <Anfrage>
    Service->>Repo: <Datenzugriff>
    Repo-->>Service: <Antwort>
    Service-->>UI: <Ergebnis>
```

## 5. Fehlermodelle und Resilienz



| Fehlerquelle | Behandlung-Schicht | Logging |
|---|---|---|
| <…> | <…> | <…> |

## 6. Vertrauensgrenzen und Datenflüsse

Regeln dieser Sektion: Eine Vertrauensgrenze liegt dort, wo Daten oder Steuerung
von außen nach innen kreuzen. Sie sitzt an einer Schnittstelle und trägt deren
`ARC-*` aus §1 oder §3 — **keine neuen Kennungen**; ein Datenfluss ohne eigene
Schnittstelle steht bei den `ARC-*` seiner Endpunkte. **Keine Bedrohungen, kein
Minderungsstand**: Ihr Ausgang steht als `LH-*` mit Prüfung, als ADR oder als
Slice in `open/` (Baseline-Regelwerk `modul-04-adrs.md` §Bedrohung, Grenze,
Ausgang; `modul-03-spec.md` §Ziel-Form: Architektur-Sicht).



| Grenze | Außen | Innen | Was kreuzt |
|---|---|---|---|
| `ARC-<NNN>` | <z. B. beliebiger Client im Netz> | <z. B. Service-Layer> | <z. B. Suchbegriff, Trefferzahl> |
