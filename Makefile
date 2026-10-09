# Makefile — point d'entrée unique du projet light-flash.
# Convention : toute commande d'installation, compilation, test, flash ou moniteur
# passe par ici (voir CLAUDE.md). `make help` liste les cibles.
#
#   make setup                              installe la chaîne d'outils (Ubuntu)
#   make build  CRATE=hardware-check        compile une crate du workspace
#   make run    RELEASE=1 PORT=/dev/ttyACM0 flash + moniteur série
#   make example CRATE=rgb-led EX=ws2812    lance un exemple d'une lib
#   make test                               tests sur l'hôte (crates sans dépendance ESP)
#   make dossier                            dist/FABRICATION.pdf, dossier à remettre au réalisateur
#   make schema                             ERC + PDF du schéma KiCad de la carte support (dist/)

SHELL := /bin/bash
.DEFAULT_GOAL := help
# rustup/cargo ne sont pas forcément dans le PATH d'un shell non interactif (CI, cron, agents).
export PATH := $(HOME)/.cargo/bin:$(PATH)
# Ubuntu récent (libxml2 2.14+) ne fournit plus libxml2.so.2, qu'exige l'esp-clang 16 installé par
# esp-idf-sys pour bindgen ; sans elle l'outil est déclaré cassé et supprimé à chaque build. Un lien
# vers libxml2.so.16 (symboles non versionnés, usage marginal par clang) suffit : make setup-compat.
XML2_COMPAT := $(HOME)/.local/lib/libxml2-compat
export LD_LIBRARY_PATH := $(XML2_COMPAT)$(if $(LD_LIBRARY_PATH),:$(LD_LIBRARY_PATH))

# ---- Paramètres ------------------------------------------------------------
CRATE   ?= light-flash
PORT    ?=
RELEASE ?= 0
EX      ?=
SECS    ?=   # durée max du moniteur série (run, example, monitor) ; vide = illimité
CHIP    := esp32c3
TARGET  := riscv32imc-esp-espidf
DIST    := dist
PARTITIONS := partitions.csv
# Version du workspace (Cargo.toml racine), nom des images publiées.
VERSION := $(shell sed -n 's/^version = "\([^"]*\)"/\1/p' Cargo.toml | head -1)
# Serveur de mises à jour local : ce PC, port 8000 (voir publish / serve-update).
UPDATE_URL ?= http://$(shell hostname -I 2>/dev/null | awk '{print $$1}'):8000
NOTES ?=

# Crates du workspace, et sous-ensemble testable sur l'hôte (sans dépendance ESP).
BINS        := light-flash hardware-check strip-test
LIBS        := light-core rgb-led wifi storage http-server improv
HOST_CRATES := light-core improv
CRATES      := $(BINS) $(LIBS)
ifeq ($(filter $(CRATE),$(CRATES)),)
$(error CRATE inconnue : "$(CRATE)". Valeurs possibles : $(CRATES))
endif

# Toolchain lue dans rust-toolchain.toml pour ne pas la dupliquer ici.
TOOLCHAIN := $(shell sed -n 's/^channel *= *"\(.*\)"/\1/p' rust-toolchain.toml)
# Les tests hôte passent par la toolchain stable : elle ignore la section
# [unstable] build-std du .cargo/config.toml, qui ne concerne que la cible ESP.
HOST_TARGET := $(shell rustc +stable -vV 2>/dev/null | sed -n 's/^host: //p')

ifeq ($(RELEASE),1)
PROFILE     := release
CARGO_FLAGS += --release
else
PROFILE     := debug
endif
# Features cargo de la crate (ex. FEATURES=debug-hooks pour les points d'entrée /api/debug/*).
FEATURES ?=
ifneq ($(FEATURES),)
CARGO_FLAGS += --features $(FEATURES)
endif

ifneq ($(PORT),)
PORT_FLAG := --port $(PORT)
endif

# ELF à flasher : le binaire de la crate, ou son exemple si EX est défini.
ELF := $(if $(EX),target/$(TARGET)/$(PROFILE)/examples/$(EX),target/$(TARGET)/$(PROFILE)/$(CRATE))

# Accès au port série : si l'utilisateur vient d'être ajouté au groupe dialout (make setup-serial)
# sans s'être reconnecté, `sg dialout -c` donne l'accès tout de suite.
IN_DIALOUT := $(filter dialout,$(shell id -nG))
CAN_SG     := $(shell grep -qE '^dialout:.*[:,]$(USER)(,|$$)' /etc/group && echo yes)
SERIAL_SH  := $(if $(IN_DIALOUT),bash -c,$(if $(CAN_SG),sg dialout -c,bash -c))
# Moniteur borné dans le temps (CI, agents) : `timeout` signale tout le groupe de processus,
# donc espflash libère le port ; le code 124 (délai atteint) n'est pas une erreur.
TIMEOUT    := $(if $(SECS),timeout $(SECS) ,)
TIMEOUT_OK := $(if $(SECS), || [ $$? -eq 124 ],)
# Sans terminal (CI, agents), espflash a besoin de --non-interactive pour son moniteur.
NONINT     := $(if $(SECS),--non-interactive,)

# hardware-check exige cfg.toml (identifiants Wi-Fi) à la racine : sans ce fichier, son build.rs
# fait échouer tout le workspace, on l'exclut donc des cibles globales.
WS_EXCLUDE := $(if $(wildcard cfg.toml),,--exclude hardware-check)

.PHONY: help setup setup-system setup-rust setup-serial setup-compat doctor \
        build build-all release check clippy fmt fmt-check lint test clean \
        run flash monitor erase example image size publish serve-update dossier schema setup-kicad

# ---- Aide ------------------------------------------------------------------
help: ## Affiche cette aide
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'
	@echo
	@echo "Variables : CRATE=$(CRATE) ($(CRATES))  RELEASE=$(RELEASE)  FEATURES=$(FEATURES)  PORT=$(PORT)  EX=$(EX)  SECS=$(SECS)  VERSION=$(VERSION)  UPDATE_URL=$(UPDATE_URL)"

# ---- Installation (Ubuntu) -------------------------------------------------
setup: setup-system setup-rust setup-compat setup-serial doctor ## Installe tout : paquets, toolchain Rust, outils ESP, accès série

setup-system: ## Paquets Ubuntu requis par esp-idf-sys, bindgen et espflash (sudo)
	sudo apt-get update
	sudo apt-get install -y build-essential curl git python3 python3-pip python3-venv \
	    cmake ninja-build clang libclang-dev pkg-config libssl-dev libudev-dev python3-markdown

setup-rust: ## Toolchains stable (tests hôte) et nightly épinglée (cible) + ldproxy + espflash
	rustup toolchain install stable
	rustup toolchain install $(TOOLCHAIN) --profile minimal --component rust-src,rustfmt,clippy
	# Avec la toolchain stable : espflash exige un rustc plus récent que le nightly épinglé.
	cargo +stable install --locked ldproxy espflash cargo-espflash

setup-serial: ## Accès à /dev/ttyACM0 : groupe dialout + règle udev (sudo, se reconnecter ensuite)
	sudo usermod -aG dialout $$USER
	printf 'SUBSYSTEM=="tty", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="1001", MODE="0660", GROUP="dialout"\n' \
	    | sudo tee /etc/udev/rules.d/99-espressif.rules >/dev/null
	sudo udevadm control --reload-rules && sudo udevadm trigger
	@echo ">> Se déconnecter puis se reconnecter pour que le groupe dialout soit pris en compte."

setup-compat: ## Lien libxml2.so.2 -> libxml2.so.16 pour esp-clang sur Ubuntu récent (sans sudo)
	@if ldconfig -p | grep -q 'libxml2.so.2 '; then echo ">> libxml2.so.2 fournie par le système, rien à faire"; \
	else SO16=$$(ldconfig -p | awk '/libxml2.so.16 /{print $$NF; exit}'); test -n "$$SO16" || { echo "libxml2.so.16 introuvable : sudo apt-get install libxml2"; exit 1; }; \
	  mkdir -p $(XML2_COMPAT) && ln -sf "$$SO16" $(XML2_COMPAT)/libxml2.so.2 && echo ">> $(XML2_COMPAT)/libxml2.so.2 -> $$SO16"; fi

setup-kicad: ## KiCad et ses bibliothèques (sudo), pour make schema
	sudo apt-get update
	sudo apt-get install -y kicad kicad-symbols kicad-footprints

doctor: ## Vérifie la présence des outils et de la carte
	@echo "Toolchain cible attendue : $(TOOLCHAIN)"
	@rustup toolchain list 2>/dev/null | grep -q "$(TOOLCHAIN)" && echo "  [ok] toolchain $(TOOLCHAIN)" || echo "  [!!] toolchain $(TOOLCHAIN) absente : make setup-rust"
	@rustup toolchain list 2>/dev/null | grep -q "^stable" && echo "  [ok] toolchain stable (tests hôte)" || echo "  [!!] toolchain stable absente : make setup-rust"
	@for t in ldproxy espflash cargo-espflash; do command -v $$t >/dev/null && echo "  [ok] $$t" || echo "  [!!] $$t absent : make setup-rust"; done
	@for p in cmake ninja clang python3 pkg-config; do command -v $$p >/dev/null && echo "  [ok] $$p" || echo "  [!!] $$p absent : make setup-system"; done
	@if ldconfig -p | grep -q 'libxml2.so.2 ' || test -e $(XML2_COMPAT)/libxml2.so.2; then echo "  [ok] libxml2.so.2 (esp-clang)"; else echo "  [!!] libxml2.so.2 absente : make setup-compat (sinon esp-clang est supprimé à chaque build)"; fi
	@id -nG | grep -qw dialout && echo "  [ok] groupe dialout" || echo "  [!!] pas dans le groupe dialout : make setup-serial"
	@python3 -c 'import markdown' 2>/dev/null && echo "  [ok] module Python markdown (make dossier)" || echo "  [--] module Python markdown absent : make setup-system (requis par make dossier)"
	@command -v kicad-cli >/dev/null && echo "  [ok] kicad-cli (make schema)" || echo "  [--] kicad-cli absent : make setup-kicad (requis par make schema)"
	@if ls /dev/ttyACM* >/dev/null 2>&1; then \
	    for d in /dev/ttyACM*; do if [ -w $$d ]; then echo "  [ok] carte : $$d"; else echo "  [!!] carte $$d non accessible en écriture (groupe dialout : se reconnecter)"; fi; done; \
	else echo "  [--] aucune carte détectée (/dev/ttyACM*)"; fi

# ---- Compilation -----------------------------------------------------------
build: ## Compile la crate (CRATE=..., RELEASE=1 pour le profil release, FEATURES=debug-hooks)
	cargo build -p $(CRATE) $(CARGO_FLAGS)

build-all: ## Compile tout le workspace, exemples compris (hardware-check seulement si cfg.toml existe)
	@test -f cfg.toml || echo ">> cfg.toml absent : hardware-check exclu (cp cfg.toml.example cfg.toml puis renseigner)"
	cargo build --workspace $(WS_EXCLUDE) --bins --examples $(CARGO_FLAGS)

release: ## Compile en release
	$(MAKE) build RELEASE=1 CRATE=$(CRATE)

check: ## cargo check sur tout le workspace (plus rapide que build)
	cargo check --workspace $(WS_EXCLUDE) --bins --examples $(CARGO_FLAGS)

clippy: ## Lint de tout le workspace (warnings = erreurs)
	cargo clippy --workspace $(WS_EXCLUDE) --bins --examples $(CARGO_FLAGS) -- -D warnings

fmt: ## Formate le code
	cargo fmt --all

fmt-check: ## Vérifie le formatage sans modifier
	cargo fmt --all -- --check

lint: fmt-check clippy ## fmt-check + clippy

test: ## Tests sur l'hôte des crates sans dépendance ESP ($(HOST_CRATES))
	@test -n "$(HOST_TARGET)" || { echo "toolchain stable absente : make setup-rust"; exit 1; }
	for c in $(HOST_CRATES); do cargo +stable test -p $$c --target $(HOST_TARGET) || exit 1; done

clean: ## Nettoie target/ et dist/
	cargo clean
	rm -rf $(DIST)

# ---- Flash / moniteur ------------------------------------------------------
run: ## Compile, flashe et ouvre le moniteur série (SECS=30 borne le moniteur seulement, jamais le flash)
	$(MAKE) flash CRATE=$(CRATE) RELEASE=$(RELEASE) PORT=$(PORT) EX=$(EX)
	$(MAKE) monitor CRATE=$(CRATE) RELEASE=$(RELEASE) PORT=$(PORT) SECS=$(SECS) EX=$(EX)

# Bootloader produit par esp-idf-sys avec notre sdkconfig (rollback OTA), plutôt que celui
# embarqué dans espflash ; le plus récent si plusieurs builds coexistent.
BOOTLOADER_CMD = ls -t target/$(TARGET)/$(PROFILE)/build/esp-idf-sys-*/out/build/bootloader/bootloader.bin | head -1

flash: build ## Flashe l'ELF + bootloader du projet + partitions.csv (jamais borné : une écriture interrompue rend la carte non amorçable)
	$(SERIAL_SH) 'espflash flash --chip $(CHIP) --bootloader "$$($(BOOTLOADER_CMD))" --partition-table $(PARTITIONS) $(PORT_FLAG) $(ELF)'
	@# Le câble écrit toujours ota_0 ; si une mise à jour OTA avait activé ota_1, le bootloader
	@# continuerait de démarrer l'ancienne image. otadata effacé = ota_0 redevient l'image active.
	$(SERIAL_SH) 'espflash erase-parts --chip $(CHIP) --partition-table $(PARTITIONS) $(PORT_FLAG) otadata'

monitor: ## Moniteur série seul (SECS=30 pour le borner)
	$(SERIAL_SH) '$(TIMEOUT)espflash monitor $(PORT_FLAG) $(NONINT) --elf $(ELF)$(TIMEOUT_OK)'

erase: ## Efface toute la flash (après changement de table de partitions)
	$(SERIAL_SH) 'espflash erase-flash $(PORT_FLAG)'

example: ## Lance un exemple d'une lib : make example CRATE=rgb-led EX=ws2812 [SECS=30]
	@test -n "$(EX)" || { echo "EX=<nom de l'exemple> requis (ex. make example CRATE=rgb-led EX=ws2812)"; exit 1; }
ifeq ($(SECS),)
	$(SERIAL_SH) 'cargo run -p $(CRATE) --example $(EX) $(CARGO_FLAGS) -- $(PORT_FLAG)'
else
	cargo build -p $(CRATE) --example $(EX) $(CARGO_FLAGS)
	$(SERIAL_SH) 'espflash flash --chip $(CHIP) $(PORT_FLAG) $(ELF)'
	$(MAKE) monitor CRATE=$(CRATE) EX=$(EX) RELEASE=$(RELEASE) PORT=$(PORT) SECS=$(SECS)
endif

image: build ## Image flashable autonome par câble (bootloader + partitions + app) dans dist/
	mkdir -p $(DIST)
	espflash save-image --chip $(CHIP) --merge --skip-padding --bootloader "$$($(BOOTLOADER_CMD))" --partition-table $(PARTITIONS) $(ELF) $(DIST)/$(CRATE)-$(PROFILE).bin
	@ls -l $(DIST)/$(CRATE)-$(PROFILE).bin

publish: ## Image release de light-flash + manifest.json dans dist/update/ (UPDATE_URL=http://pc:8000 NOTES="...")
	cargo build -p light-flash --release
	mkdir -p $(DIST)/update
	espflash save-image --chip $(CHIP) target/$(TARGET)/release/light-flash $(DIST)/update/light-flash-$(VERSION).bin
	@cd $(DIST)/update && SHA=$$(sha256sum light-flash-$(VERSION).bin | cut -d' ' -f1) && SIZE=$$(stat -c %s light-flash-$(VERSION).bin) \
	  && printf '{\n  "version": "%s",\n  "url": "%s/light-flash-%s.bin",\n  "sha256": "%s",\n  "size": %s,\n  "notes": "%s"\n}\n' \
	     "$(VERSION)" "$(UPDATE_URL)" "$(VERSION)" "$$SHA" "$$SIZE" "$(NOTES)" > manifest.json && cat manifest.json
	@echo ">> Servir avec : make serve-update ; côté lampe, serveur de mises à jour = $(UPDATE_URL)"

serve-update: ## Sert dist/update/ sur le port 8000 (Ctrl-C pour arrêter)
	python3 -m http.server 8000 --bind 0.0.0.0 --directory $(DIST)/update

size: build ## Taille de l'ELF produit
	@ls -l $(ELF)

# ---- Documents -------------------------------------------------------------
DOSSIER_MD  := FABRICATION.md
DOSSIER_CSS := assets/dossier.css

dossier: ## Génère dist/FABRICATION.pdf, le dossier à remettre au réalisateur (python3-markdown + Chrome sans tête)
	@python3 -c 'import markdown' 2>/dev/null || { echo "module Python markdown absent : make setup-system"; exit 1; }
	@command -v google-chrome >/dev/null || { echo "google-chrome absent (rendu PDF)"; exit 1; }
	mkdir -p $(DIST)
	{ printf '<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>Dossier de fabrication light-flash</title><style>\n'; \
	  cat $(DOSSIER_CSS); printf '</style></head><body>\n'; \
	  python3 -m markdown -x tables -x fenced_code -o html $(DOSSIER_MD); printf '</body></html>\n'; } > $(DIST)/FABRICATION.html
	google-chrome --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf=$(DIST)/FABRICATION.pdf file://$(CURDIR)/$(DIST)/FABRICATION.html 2>/dev/null
	@ls -l $(DIST)/FABRICATION.pdf

SCHEMA := hardware/carte-support/carte-support.kicad_sch

schema: ## Contrôle électrique (ERC) du schéma KiCad de la carte support et export PDF dans dist/ (kicad-cli requis)
	@command -v kicad-cli >/dev/null || { echo "kicad-cli absent : make setup-kicad"; exit 1; }
	mkdir -p $(DIST)
	@# Rapport complet (avertissements compris), puis échec seulement sur les erreurs.
	kicad-cli sch erc --severity-all -o $(DIST)/carte-support-erc.txt $(SCHEMA) >/dev/null ; tail -1 $(DIST)/carte-support-erc.txt
	kicad-cli sch erc --severity-error --exit-code-violations -o $(DIST)/carte-support-erc-erreurs.txt $(SCHEMA) >/dev/null || { cat $(DIST)/carte-support-erc-erreurs.txt ; exit 1 ; }
	kicad-cli sch export pdf -o $(DIST)/carte-support.pdf $(SCHEMA)
	@ls -l $(DIST)/carte-support.pdf
