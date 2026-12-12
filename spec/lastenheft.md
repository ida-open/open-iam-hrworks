# Lastenheft — Open IAM HR WORKS Adapter

**Version:** 0.1.0

<!--
**Version:** 0.1.0 (`Major.Minor.Patch`). Ab `Accepted` ist der Bump der
Fußabdruck des Change Requests; **welche Stelle** steigt, deklariert dein Repo
in `harness/conventions.md` (Baseline-Regelwerk
`grundlagen-source-precedence.md` §Spec-Stratifizierung).
-->

**Status:** Draft

<!--
**Status:** Draft | In Review | Accepted — gilt dem **Dokument**, nicht der
einzelnen Anforderung. Vor `Accepted` frei änderbar, ohne Change Request, ohne
Historie-Zeile; ab `Accepted` ist jede Änderung eine Vertragsänderung
(Baseline-Regelwerk `grundlagen-source-precedence.md`
§Spec-Stratifizierung).
-->

**Autor:** Projektverantwortlicher (noch zu bestätigen), **Datum:** 2026-12-05.

## 1. Zweck und Geltungsbereich

Open IAM HR WORKS Adapter stellt Personalbestände aus HR WORKS als führende Identitätsquelle für Open IAM bereit. Ziel
ist die nachvollziehbare, sichere Übernahme von Personaldaten für den durch Open IAM gesteuerten Identitätslebenszyklus,
ohne manuelle Dateiübertragung und ohne Änderungen im HR-System.

Der Adapter ist ein unabhängig veröffentlichbares Erweiterungsprodukt. Er nutzt den öffentlichen Quellvertrag von Open
IAM; die Verantwortung für Mapping, Identitätsabgleich, Freigaben, Lebenszyklusentscheidungen und Provisionierung
verbleibt bei Open IAM. Der Adapter trifft keine eigenständigen Entscheidungen über Kontensperrungen oder Löschungen.

Der initiale Lieferumfang umfasst einen lesenden Adapter, Betriebs- und Integrationsdokumentation sowie automatisierte
Vertrags- und Integrationstests gegen HTTP-Testdoubles sowie Abnahmetests gegen einen realen HR WORKS-Testmandanten. Die
unterstützten
Produktversionen und die kompatiblen Open-IAM-Versionen müssen vor der ersten Freigabe nachgewiesen und veröffentlicht
werden.

Externe Bezugsgrundlagen (Versionsstände vor Freigabe festzulegen):

- Open IAM: <https://github.com/ida-open/open-iam> — öffentlicher Quellvertrag und Anforderungen an führende Quellen.
- HR WORKS Developer Hub: <https://developers.hrworks.de/>.
- OpenAPI v2: <https://api.hrworks.de/v2/openapi.yaml>.

## 2. Stakeholder

| Stakeholder                                 | Rolle                           | Erwartung                                                       |
| ------------------------------------------- | ------------------------------- | --------------------------------------------------------------- |
| Projektverantwortlicher                     | Auftraggeber und Maintainer     | Unabhängig wartbarer, veröffentlichbarer Adapter                |
| Open-IAM-Integrator                         | Einbindung in eine Installation | Kompatibler Quellvertrag und dokumentierte Konfiguration        |
| IAM-Betreiber                               | Betrieb und Überwachung         | Vollständige Bestände, sichere Fehlerbehandlung und Diagnose    |
| HR-Verantwortlicher                         | Fachliche Datenverantwortung    | Korrekte Übernahme ohne Veränderung von Personaldaten           |
| HR WORKS-Administrator                      | Verwaltung des Quellsystems     | Begrenzte Leserechte und kontrollierbare Zugriffe               |
| Datenschutz- und Sicherheitsverantwortliche | Kontrolle                       | Datenminimierung, Mandantentrennung und Schutz von Zugangsdaten |

## 3. Funktionale Anforderungen

<!--
Regeln dieser Sektion: ID-Schema `<PREFIX>-FA-<NN>` — mit Bereichssegment
`<PREFIX>-FA-<BEREICH>-<NNN>`, wenn dein Repo den Zählraum je Sub-Area führt
(Baseline-Regelwerk `grundlagen-source-precedence.md` §Vergabe). Das Präfix ist im ganzen
Repo dasselbe und taucht in Make-Target-Kommentaren, ADRs und Commits wieder auf
(Baseline-Regelwerk `grundlagen-source-precedence.md` §ID-Schema als Klammer). Jede
Anforderung trägt drei Pfade — Happy · Boundary · Negative — plus Out-of-Scope
(Baseline-Regelwerk `modul-03-spec.md` §Ziel-Form: Akzeptanzkriterium). Eine
Anforderung, deren Bedarf ersatzlos entfällt, wird **nicht gelöscht**, sondern
trägt den Vermerk *zurückgezogen* im Titel; die Nummer bleibt vergeben
(Baseline-Regelwerk `grundlagen-source-precedence.md` §Spec-Stratifizierung).
-->

### LH-FA-01 — Einbindung als führende Quelle

**Beschreibung:** Der Adapter muss über den öffentlichen Quellvertrag von Open IAM als eigenständige Erweiterung nutzbar
sein.

**Akzeptanzkriterien:**

- **Happy Path:** Given eine kompatible Installation und eine gültige Quellenbindung, when ein Bestandslauf gestartet
  wird, then erhält Open IAM einen vertragskonformen Bestand.
- **Boundary:** Given mehrere konfigurierte Quellen, when der Adapter eingebunden wird, then bleibt jede Bindung
  unabhängig.
- **Negative:** Given eine inkompatible Vertragsversion, when die Integration geprüft wird, then wird sie nicht als
  unterstützt ausgewiesen.

**Out-of-Scope:** Änderungen am Open-IAM-Kern.

### LH-FA-02 — Betreiberbindung und Authentifizierung

**Beschreibung:** Der Betreiber muss die HR WORKS-Instanz und den technischen Lesezugang je Quellenbindung
konfigurieren können. Zugangsdaten werden über den von Open IAM vorgesehenen Geheimniszugriff bereitgestellt.

**Akzeptanzkriterien:**

- **Happy Path:** Given eine gültige Bindung, when der Bestand angefordert wird, then erfolgt der Zugriff auf die
  konfigurierte Instanz.
- **Boundary:** Given zwei Bindungen mit verschiedenen Zugangsdaten, when beide verwendet werden, then bleiben die
  Zugänge getrennt.
- **Negative:** Given ungültige oder fehlende Zugangsdaten, when der Abruf beginnt, then schlägt er ohne
  Bestandsfreigabe fehl.

**Out-of-Scope:** Interaktive Benutzeranmeldung und Verwaltung von HR-Benutzern.

### LH-FA-03 — Vollständiger Personalbestand

**Beschreibung:** Der Adapter muss sämtliche für die vereinbarte Quellenabgrenzung relevanten Personalobjekte
vollständig abrufen, einschließlich relevanter inaktiver und ausgeschiedener Beschäftigter.

**Akzeptanzkriterien:**

- **Happy Path:** Given ein Bestand über mehrere Ergebnisseiten, when er abgerufen wird, then sind alle relevanten
  Datensätze enthalten.
- **Boundary:** Given ein tatsächlich leerer Bestand, when er abgerufen wird, then wird er gemäß dem
  Open-IAM-Quellvertrag behandelt und nicht mit einem Abruffehler verwechselt.
- **Negative:** Given eine fehlende Ergebnisseite oder erkennbare unvollständige Antwort, when der Abruf erfolgt, then
  wird kein erfolgreicher Teilbestand geliefert.

**Out-of-Scope:** Delta-Synchronisation und Webhooks.

### LH-FA-04 — Stabile Personenidentifikation

**Beschreibung:** Der Adapter muss eine stabile, innerhalb der Quellenbindung eindeutige Personenkennung liefern. Die
fachliche Bedeutung der HR WORKS-Kennung und ihre Stabilität bei Änderungen und Wiedereintritt müssen dokumentiert sein.

**Akzeptanzkriterien:**

- **Happy Path:** Given eine Person mit gültiger Kennung, when ihre Kontaktdaten geändert werden, then bleibt ihre
  Quellenkennung gleich.
- **Boundary:** Given ein Wiedereintritt, when die Daten übernommen werden, then wird die dokumentierte
  Identitätssemantik angewandt.
- **Negative:** Given eine fehlende oder widersprüchliche Kennung, when sie erkannt wird, then erfolgt die
  vertragsgemäße Defekt- oder Fehlerbehandlung ohne erfundene Kennung.

**Out-of-Scope:** Automatische Zusammenführung verschiedener Personalakten anhand von Namen.

### LH-FA-05 — Konfigurierbare Personaldaten

**Beschreibung:** Der Adapter muss die für das Open-IAM-Mapping angeforderten und unterstützten Felder bereitstellen.
Dazu gehören mindestens Kennung, Vorname, Nachname, dienstliche E-Mail, Eintritt, Austritt, Beschäftigungsstatus,
Organisationseinheit, Arbeitgeber und Vorgesetztenbezug, soweit im unterstützten Datenmodell vorhanden.

**Akzeptanzkriterien:**

- **Happy Path:** Given gültige Feldanforderungen, when der Bestand gelesen wird, then stehen die angeforderten Werte im
  vereinbarten Quellformat bereit.
- **Boundary:** Given ein optionales nicht gepflegtes Feld, when es gelesen wird, then wird sein Fehlen vertragsgemäß
  dargestellt.
- **Negative:** Given ein unbekanntes oder nicht zugängliches Pflichtfeld, when es angefordert wird, then wird der Abruf
  vertragsgemäß abgelehnt.

**Out-of-Scope:** Beliebige Ausführung von Abfragen oder HR-Berichten.

### LH-FA-06 — Eintritt und Austritt

**Beschreibung:** Der Adapter muss die für den Identitätslebenszyklus relevanten Eintritts- und Austrittsinformationen
unverfälscht und bezogen auf den von Open IAM vorgegebenen Laufstichtag bereitstellen.

**Akzeptanzkriterien:**

- **Happy Path:** Given eine Person mit gepflegtem Austrittsdatum, when der Bestand gelesen wird, then wird das fachlich
  zutreffende Datum geliefert.
- **Boundary:** Given ein zukünftiger Eintritt oder Austritt beziehungsweise ein Ereignis am Laufstichtag, when der
  Bestand gelesen wird, then gilt die dokumentierte Stichtagssemantik.
- **Negative:** Given widersprüchliche oder ungültige Datumsangaben, when sie erkannt werden, then erfolgt die
  vertragsgemäße Defektbehandlung ohne erfundenes Austrittsdatum.

**Out-of-Scope:** Entscheidung über Aktivierung oder Deaktivierung von Identitäten.

### LH-FA-07 — Mehrere Personalakten und Beschäftigungen

**Beschreibung:** Der Adapter muss die unterstützte Semantik für mehrere Personalakten, Arbeitgeberwechsel und
Wiedereintritt offenlegen und darf mehrdeutige Zuordnungen nicht stillschweigend auflösen.

**Akzeptanzkriterien:**

- **Happy Path:** Given eine eindeutig zuordenbare Personalakte, when sie gelesen wird, then entsteht ein eindeutiger
  Quelldatensatz.
- **Boundary:** Given mehrere Akten zu einer Person, when sie auftreten, then wird die dokumentierte und nachgewiesene
  Zuordnungsregel angewandt oder die Mehrdeutigkeit ausgewiesen.
- **Negative:** Given nicht auflösbare widersprüchliche Daten, when sie erkannt werden, then wird kein scheinbar
  eindeutiger Datensatz erzeugt.

**Out-of-Scope:** Heuristische Personenverknüpfung außerhalb des Quellvertrags.

### LH-FA-08 — Konsistenter Snapshot

**Beschreibung:** Der Adapter muss einen vollständigen, reproduzierbar identifizierbaren Snapshot nach dem öffentlichen
Quellvertrag liefern.

**Akzeptanzkriterien:**

- **Happy Path:** Given unveränderte relevante Quelldaten, when sie erneut abgerufen werden, then entsteht derselbe
  vertragsgemäße Digest.
- **Boundary:** Given eine abweichende Reihenfolge derselben Datensätze, when sie abgerufen werden, then bleibt der
  Digest gleich, soweit der Quellvertrag dies verlangt.
- **Negative:** Given ein Abbruch während der Bestandsermittlung, when er auftritt, then wird kein erfolgreicher
  Snapshot bereitgestellt.

**Out-of-Scope:** Eine vom HR-System nicht angebotene transaktionale Snapshot-Isolation vortäuschen.

### LH-FA-09 — Fehler- und Defektbehandlung

**Beschreibung:** Der Adapter muss Abruffehler von fachlich defekten Datensätzen unterscheiden und die Fehlersemantik
des öffentlichen Quellvertrags einhalten.

**Akzeptanzkriterien:**

- **Happy Path:** Given ein gültiger Bestand, when er verarbeitet wird, then werden keine Fehler gemeldet.
- **Boundary:** Given ein einzelner defekter Datensatz, when er erkannt wird, then wird er nach Quellvertrag behandelt.
- **Negative:** Given ein Timeout, eine ungültige Antwort oder eine überschrittene Bestandsgrenze, when sie auftritt,
  then wird der Abruf mit dem vorgesehenen Fehler beendet.

**Out-of-Scope:** Eigenständige Freigabe eines fehlerhaften Bestands.

### LH-FA-10 — Lesender Zugriff

**Beschreibung:** Der Adapter darf keine fachlichen Änderungen in HR WORKS auslösen.

**Akzeptanzkriterien:**

- **Happy Path:** Given ein leseberechtigter technischer Benutzer, when ein Lauf erfolgt, then bleiben die HR-Daten
  unverändert.
- **Boundary:** Given ein wiederholter Abruf, when er erfolgt, then werden keine Personalobjekte verändert.
- **Negative:** Given eine Operation würde eine fachliche Änderung erfordern, when sie angefordert wird, then wird sie
  nicht ausgeführt.

**Out-of-Scope:** Provisionierungsziel, Rückschreiben und Benutzerverwaltung.

## 4. Nichtfunktionale Anforderungen und Randbedingungen

### LH-QA-01 — Sicherheit des Zugriffs

- **Anforderung:** Produktive Zugriffe erfolgen verschlüsselt mit überprüfter Serveridentität und einem auf
  erforderliche Leserechte beschränkten technischen Zugang. Geheimnisse erscheinen weder in Logs noch in Fehlermeldungen
  oder veröffentlichten Testartefakten.
- **Messmethode:** Integrationstests mit ungültigem Zertifikat, fehlenden Berechtigungen und synthetischen Geheimnissen;
  Prüfung der aufgezeichneten Ausgaben und HR-Berechtigungen.

### LH-QA-02 — Mandantentrennung und Datenminimierung

- **Anforderung:** Daten und Zugangsdaten verschiedener Quellenbindungen dürfen nicht vermischt werden. Der Adapter
  übernimmt nur für den Quellvertrag und das konfigurierte Mapping erforderliche Personaldaten.
- **Messmethode:** Tests mit zwei getrennten Instanzen beziehungsweise Mandanten, unterschiedlichen Zugangsdaten und
  disjunkten Testbeständen; Prüfung der übertragenen Felder.

### LH-QA-03 — Begrenzter Ressourcenverbrauch

- **Anforderung:** Abrufe müssen endliche Zeit-, Größen- und Wiederholungsgrenzen besitzen. Überschreitungen führen zu
  einem kontrollierten Fehler ohne erfolgreichen Teilbestand.
- **Messmethode:** Tests mit verzögerten Antworten, großen Beständen und wiederholten temporären Fehlern. Konkrete
  Lastprofile und Grenzwerte sind vor Abnahme festzulegen.

### LH-QA-04 — Vertragskompatibilität

- **Anforderung:** Jede als unterstützt veröffentlichte Open-IAM-Version muss den für den Adapter anwendbaren
  öffentlichen Quellvertrag erfüllen.
- **Messmethode:** Automatisierte Port-Contract-Tests mit dem bereitgestellten Open-IAM-Testkit, soweit verfügbar, und
  dokumentierte Kompatibilitätsmatrix.

### LH-QA-05 — Reale und reproduzierbare Integrationstests

- **Anforderung:** Der reguläre Build muss ohne SaaS-Zugang mit lokalen HTTP-Testdoubles möglich sein. Die
  Produktabnahme muss
  gegen einen realen HR WORKS-Testmandanten mit synthetischen Daten erfolgen. Tests müssen unter anderem Pagination,
  Berechtigungen, Eintritt, Austritt,
  inaktive Personalakten und Fehlerfälle abdecken. Ein Emulator allein genügt nicht als Nachweis der
  Produktkompatibilität.
- **Messmethode:** Wiederholbarer Aufbau containerbasierter HTTP-Testdoubles und Ausführung der Integrationssuite;
  separat dokumentierter Live-Test gegen einen autorisierten Testmandanten.

### LH-QA-06 — Betriebs- und Integrationsdokumentation

- **Anforderung:** Für jede freigegebene Version müssen Installation, kompatible Produktversionen, benötigte Leserechte,
  Konfiguration, unterstützte Felder, Stichtags- und Kennungssemantik, bekannte Einschränkungen und Fehlerdiagnose
  dokumentiert sein.
- **Messmethode:** Unabhängige Einrichtung anhand der veröffentlichten Anleitung und erfolgreicher Bestandsabruf.

### LH-RB-01 — Unabhängigkeit vom Kernframework

- **Art:** technisch
- **Vorgabe:** Eigenständiges Repository und eigenständig versionierbares Artefakt; Abhängigkeit ausschließlich von
  veröffentlichten, für Erweiterungen vorgesehenen Open-IAM-Verträgen. Keine Pflichtabhängigkeit des Kernframeworks vom
  Adapter.
- **Nachweis:** Prüfung der veröffentlichten Abhängigkeiten und Einbindung in eine kompatible Open-IAM-Installation.

### LH-RB-02 — Lizenzabgrenzung

- **Art:** rechtlich und technisch
- **Vorgabe:** Der Adapter soll unter MIT veröffentlicht werden. HR WORKS bleibt ein kommerzieller SaaS-Dienst.
  API-Nutzungsbedingungen, Zugangsrechte und Rechte an
  Testdaten sind vor Freigabe zu prüfen. Keine proprietären Implementierungsbestandteile übernehmen.
- **Nachweis:** Lizenz- und Abhängigkeitsprüfung, Prüfung der ausgelieferten Artefakte und Dokumentation der
  Drittsoftware. Rechtliche Freigabe bei unklarer Abgrenzung.

### LH-RB-03 — Unterstützte Schnittstelle

- **Art:** technisch
- **Vorgabe:** Zugriff über die dokumentierte HR WORKS-REST-Schnittstelle; keine direkte Datenbankanbindung und keine
  zwingende Installation eigener Erweiterungen im HR-System.
- **Nachweis:** Integrationstest gegen einen autorisierten HR WORKS-Testmandanten und Prüfung der verwendeten
  Schnittstellen.

## 5. Globale Out-of-Scope-Punkte

- Schreibender Zieladapter und Provisionierung in HR WORKS.
- HR-Fachprozesse wie Gehaltsabrechnung, Urlaubsverwaltung, Recruiting und Zeiterfassung.
- Echtzeitabgleich über Webhooks oder Delta-Feeds.
- Eigenständige Identitätsverwaltung, Freigabeworkflows und Lebenszyklusentscheidungen.
- Garantie der Kompatibilität mit beliebigen kundenspezifischen Attribute oder nicht freigegebenen Produktversionen.
- Bereitstellung eines produktiven HR WORKS-Mandanten als Bestandteil des Adapterlieferumfangs.

## 6. Glossar

| Begriff        | Bedeutung im Lastenheft                                                        |
| -------------- | ------------------------------------------------------------------------------ |
| Open IAM       | Framework zur Verwaltung und Provisionierung von Identitäten                   |
| HR WORKS       | Kommerzielles HR-System als SaaS                                               |
| Attribut       | Dokumentiertes Feld des HR WORKS-Personalobjekts                               |
| Person         | Personalobjekt im unterstützten HR-Datenmodell                                 |
| Quellenbindung | Betreiberseitige Zuordnung einer Quelle zu Instanz und Zugang                  |
| Snapshot       | Vollständiger Bestand gemäß öffentlichem Open-IAM-Quellvertrag                 |
| Digest         | Vertragsgemäßer Fingerabdruck eines Snapshots                                  |
| Laufstichtag   | Von Open IAM vorgegebener fachlicher Bezugstag                                 |
| Defekt         | Fachlich nicht verlässlich interpretierbarer Quelldatensatz gemäß Quellvertrag |
| Mandant        | Eigenständiges HR WORKS-Kundenkonto                                            |

## 7. Historie

<!--
Regeln dieser Sektion: Ab Status `Accepted` ist **jede** Änderung an diesem
Dokument eine Vertragsänderung — auch das **Hinzufügen** einer neuen
Anforderung. Sie entsteht **nur** aus einem Change Request, nie aus einem
ADR oder Slice. Fußabdruck pro angenommenem CR: Version-Bump oben plus eine
Zeile hier, mit dem CR unter „Verweis" (Baseline-Regelwerk
`grundlagen-source-precedence.md` §Spec-Stratifizierung).

**Einzige Ausnahme: die Tatsachenberichtigung** — eine Stelle, die etwas anderes
behauptete, als vereinbart war. Sie braucht keinen Change Request, wenn sie hier
**als solche ausgewiesen** ist und keine Aussage einer Anforderung berührt;
„Verweis" trägt dann `—`. Wer eine Sinn-Änderung so etikettiert, hat die
Trennung von Entscheidung und Umsetzung verloren.

Sind Auftraggeber und Entwickler **dieselbe Person**, fehlt nur die
Ticket-Form, nicht der Vorgang. Dann trägt der **Commit** die Trennung: Die
Änderung an dieser Datei liegt in einem eigenen Commit, **vor** dem Slice, der
sie umsetzt — und „Verweis" nennt diesen Vorgang statt eines Tickets.

**Auch hier gilt die Decken-Regel:** keine ADR, kein Slice, kein Carveout,
keine Welle, kein Verweis auf `specification.md` oder `architecture.md` — in
keiner Spalte. Kein Spec-Stratum nimmt seine Historie davon aus. Die Spalte
„Verweis" trägt den **externen** CR; der steht außerhalb des Repos und damit
außerhalb der Referenz-Richtung. Wer im Repo bemerkt hat, dass eine Änderung
nötig wird, hält das auf seiner Seite fest — etwa in der Closure-Notiz des
Slice (Baseline-Regelwerk `modul-03-spec.md`
§Ziel-Form: Akzeptanzkriterium).
-->

| Version | Datum      | Änderung          | Verweis |
| ------- | ---------- | ----------------- | ------- |
| 0.1.0   | 2026-12-05 | Initialer Entwurf | —       |
