# harness/mk/environment.mk — Tool-/Versions-Check-Fragment, emittiert von
# ai-harness-init. Erster Check der Gates-Kante: die Praeferenz-Zeile unten stellt
# environment-check vor alle Checks auf GATE_CHECKS, unabhaengig von der Alphabet-
# Ordnung dieses Fragments — spaeter eingebundene Fragmente haengen ihre Checks nur
# hinten an. Ein Umgebungs-Befund endet dem Lauf, bevor ein Gate gegen fehlendes
# Werkzeug falsch faerbt (erster Check der Gates-Kante).
#
# Grenze der Reihenfolge: die Zeile traegt die Prerequisite-Reihenfolge der
# Aggregator-Kette, keine Parallelitaets-Zusage — mit make -j laufen die Checks
# parallel; die Reihenfolge sagt, was zuerst anfaerbt, nicht dass der Lauf
# zeitlich am Umgebungs-Befund endet.
GATE_CHECKS := environment-check $(GATE_CHECKS)

.PHONY: environment-check

environment-check: ## Umgebungs-Befund je Werkzeug: Inventar-Soll am Host feststellen — IN gates (docker-los)
	@bash tools/harness/environment-check.sh
