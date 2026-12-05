# d-check.mk — Doku-Referenz-Gate via d-check. Emittiert von ai-harness-init,
# adaptiert aus `d-check --print-mk`: doc-check -> docs-check (das Befund-Gate,
# einziges als Gate behauptetes Target) und DCHECK_DIGEST auf den erzeugenden
# Image-Digest gepinnt (Reproduzierbarkeit). advisory doc-*-Targets verbatim, ohne
# die Kennungen aus dem Register von d-check in Kommentaren und Hilfetexten.
# Einbinden: `include d-check.mk`; eigene .d-check.yml danebenlegen.
DCHECK_IMAGE ?= ghcr.io/pt9912/d-check:v0.93.0
DCHECK_DIGEST ?= sha256:f7fb90800be0e3953bd8a64bc325a97a48bcaee08417f975fbb5996171846212
# TRACE_FLAGS: optionale Flags für die RTM-Targets (z. B. --json).
TRACE_FLAGS ?=

# Ein gesetzter DCHECK_DIGEST sticht den Tag von DCHECK_IMAGE.
ifeq ($(strip $(DCHECK_DIGEST)),)
DCHECK_REF := $(DCHECK_IMAGE)
else
DCHECK_REF := ghcr.io/pt9912/d-check@$(DCHECK_DIGEST)
endif

# Host-Carrier-Weg: die Rezepte fahren $(DCHECK_RUN) — das gefetchte d-check
# am Host (make dcheck-fetch legt die Ablage ab), wenn sie liegt; sonst bleibt
# der docker-Lauf der Rueffall am opt-in Weg. Beide Formen lesen denselben Pin
# (DCHECK_REF).
DCHECK_CARRIER ?= .harness/state/bin/d-check

ifeq ($(wildcard $(DCHECK_CARRIER)),)
DCHECK_RUN = docker run --rm --network none -v "$(CURDIR):/repo:ro" $(DCHECK_REF)
else
DCHECK_RUN = "$(DCHECK_CARRIER)"
endif

.PHONY: docs-check
docs-check: ## Doku-Referenzen prüfen (Befund-Gate)
	$(DCHECK_RUN)

.PHONY: doc-trace
doc-trace: ## Requirements Traceability Matrix auf stdout (advisory)
	$(DCHECK_RUN) --trace $(TRACE_FLAGS)

.PHONY: doc-complete
doc-complete: ## Vollständigkeits-Gate: Requirements-Waise ⇒ Exit 1
	$(DCHECK_RUN) --trace --require-complete $(TRACE_FLAGS)

.PHONY: doc-doctor
doc-doctor: ## erklärende Diagnose mit Fix-Kandidaten
	$(DCHECK_RUN) --doctor

.PHONY: doc-repair
doc-repair: ## Reparatur-Patch (unified diff) auf stdout, git-apply-rein
	@$(DCHECK_RUN) --repair

.PHONY: doc-immutable
doc-immutable: ## Doc-/ADR-Immutabilität via git-Diff (Modul vcs); RANGE=base..head oder STAGED=1
	$(DCHECK_RUN) --enable vcs --disable links --disable anchors --disable ids --disable matrix --disable external --disable codepaths --disable spans --disable hostpaths --disable diagrams --disable versions --disable pins --disable immutable --disable commits --disable planning --disable tracked --disable targets --disable citations --disable sources --disable structure --disable workflows --disable reviews --disable mentions --disable file --disable metrics --disable pinsync --disable linelength $(if $(STAGED),--staged,--range $(RANGE))

.PHONY: doc-commits
doc-commits: ## Commit-Message-Traceability via Modul commits; RANGE=base..head
	$(DCHECK_RUN) --enable commits --disable links --disable anchors --disable ids --disable matrix --disable external --disable codepaths --disable spans --disable hostpaths --disable diagrams --disable versions --disable pins --disable immutable --disable vcs --disable planning --disable tracked --disable targets --disable citations --disable sources --disable structure --disable workflows --disable reviews --disable mentions --disable file --disable metrics --disable pinsync --disable linelength --range $(RANGE)

.PHONY: doc-planning
doc-planning: ## Planning-Lifecycle-Konsistenz (Roadmap <-> in-progress) via Modul planning; hermetisch, ohne Range
	$(DCHECK_RUN) --enable planning --disable links --disable anchors --disable ids --disable matrix --disable external --disable codepaths --disable spans --disable hostpaths --disable diagrams --disable versions --disable pins --disable immutable --disable vcs --disable commits --disable tracked --disable targets --disable citations --disable sources --disable structure --disable workflows --disable reviews --disable mentions --disable file --disable metrics --disable pinsync --disable linelength

.PHONY: doc-tracked
doc-tracked: ## Getrackt-Status aufloesbarer Referenz-Ziele via Modul tracked; braucht .git im Mount, ohne Range
	$(DCHECK_RUN) --enable tracked --disable links --disable anchors --disable ids --disable matrix --disable external --disable codepaths --disable spans --disable hostpaths --disable diagrams --disable versions --disable pins --disable immutable --disable vcs --disable commits --disable planning --disable targets --disable citations --disable sources --disable structure --disable workflows --disable reviews --disable mentions --disable file --disable metrics --disable pinsync --disable linelength

.PHONY: doc-targets
doc-targets: ## Deklarations-Konsistenz Doku<->Build-Targets via Modul targets; hermetisch, ohne Range
	$(DCHECK_RUN) --enable targets --disable links --disable anchors --disable ids --disable matrix --disable external --disable codepaths --disable spans --disable hostpaths --disable diagrams --disable versions --disable pins --disable immutable --disable vcs --disable commits --disable planning --disable tracked --disable citations --disable sources --disable structure --disable workflows --disable reviews --disable mentions --disable file --disable metrics --disable pinsync --disable linelength

.PHONY: doc-structure
doc-structure: ## Struktur-Invarianten innerhalb der Dokumente via Modul structure; hermetisch, ohne Range
	$(DCHECK_RUN) --enable structure --disable links --disable anchors --disable ids --disable matrix --disable external --disable codepaths --disable spans --disable hostpaths --disable diagrams --disable versions --disable pins --disable immutable --disable vcs --disable commits --disable planning --disable tracked --disable targets --disable citations --disable sources --disable workflows --disable reviews --disable mentions --disable file --disable metrics --disable pinsync --disable linelength

.PHONY: doc-usage
doc-usage: ## Aufruf und Optionen von d-check selbst (--help)
	@$(DCHECK_RUN) --help

.PHONY: doc-manual
doc-manual: ## Handbuch und Spezifikation von d-check lesen; MANUAL=<begriff>
	@$(DCHECK_RUN) --manual "$(MANUAL)"

.PHONY: doc-help
doc-help: ## diese Liste der doc-*-Targets
	@grep -hE '^docs?-[a-z-]+:.*## ' $(MAKEFILE_LIST) | sort | sed -E 's/:.*## /  /'
