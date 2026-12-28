.DEFAULT_GOAL := help
.DELETE_ON_ERROR:

PORT ?= 8000
APP := Pazaak.app
BIN := $(APP)/Contents/MacOS/Pazaak
WASM := web/game.wasm
HTML := Pazaak.html
ZIP := Pazaak-Web.zip
CORE := native/Game.swift native/Modes.swift
ART := $(wildcard recovery/bitmaps/PZ_*.bmp)
FORMS := recovery/forms/UnitMain.dfm recovery/forms/UnitAbout.dfm

.PHONY: help all build mac native web wasm run run-mac run-web console serve \
        test test-mac test-web test-ui

help:
	@printf '%s\n' \
	  'Запуск с автоматической сборкой при изменениях' \
	  '  make run         Открыть Pazaak.app' \
	  '  make run-web     Открыть Pazaak.html в браузере' \
	  '  make console     Играть в Терминале' \
	  '  make run-v2      Открыть переиздание в браузере' \
	  '  make run-v1      Открыть классическую веб-версию' \
	  '  make serve       Обе версии на localhost (PORT=8000)' \
	  '  make serve-v1    Сервер только для классики' \
	  '  make v2          Собрать сайт и Pazaak-V2.zip' \
	  '  make test-v2     Тест переиздания (нужен jsdom 23)' \
	  '' \
	  'Сборка' \
	  '  make build       macOS и обе веб-версии' \
	  '  make mac         Приложение macOS' \
	  '  make web         HTML и ZIP для хостинга' \
	  '  make wasm        Только модуль WebAssembly' \
	  '  make -B build    Пересобрать всё' \
	  '' \
	  'Проверки' \
	  '  make test        Тесты macOS и сравнение Swift с Wasm' \
	  '  make test-ui     Проверить HTML (нужен jsdom 23)' \
	  '  make test-pwa    Проверить манифест и офлайн-кэш V2' \
	  '  make test-storage Проверить звук и localStorage (jsdom 23)'

all build: mac web v2
native mac: $(BIN)
wasm: $(WASM)
web: $(HTML)

$(BIN): $(wildcard native/*.swift) native/build.sh native/resources.py native/Info.plist \
        mus_a_503.mp3 recovery/Readme-2005.txt $(FORMS) $(ART)
	bash native/build.sh

$(WASM): $(CORE) web/Bridge.swift web/compile.sh
	bash web/compile.sh

# build.py reads the app resources and writes both outputs in one pass.
ifeq ($(wildcard $(ZIP)),)
.PHONY: $(HTML)
endif
$(HTML): $(BIN) $(WASM) web/build.py web/page.html web/app.js web/runtime.js
	python3 web/build.py

run run-mac: mac
	open "$(APP)"

run-web: web
	open "$(HTML)"

console: mac
	@"$(BIN)" --console

# Serve only the bundled game, never the project or local profiles.
serve-v1: web
	@set -eu; dir=$$(mktemp -d); trap 'rm -f "$$dir/index.html"; rmdir "$$dir"' EXIT; \
	cp "$(HTML)" "$$dir/index.html"; \
	echo "http://127.0.0.1:$(PORT)/  (Ctrl+C для остановки)"; \
	python3 -m http.server "$(PORT)" --bind 127.0.0.1 --directory "$$dir"

test: test-mac test-web

test-mac: mac
	"$(BIN)" --test

test-web: web
	@set -eu; dir=$$(mktemp -d); trap 'rm -f "$$dir/compare"; rmdir "$$dir"' EXIT; \
	swiftc -module-cache-path "$${TMPDIR:-/tmp}/pazaak-modules" $(CORE) web/Compare.swift -o "$$dir/compare"; \
	node web/compare.cjs "$$dir/compare"
	unzip -p "$(ZIP)" index.html | cmp - "$(HTML)"

test-ui: web
	node web/test.cjs

# Both editions share the same Swift/Wasm engine. The classic standalone
# files remain available even when the remastered edition is not built.
.PHONY: v1 v2 site run-v1 run-v2 serve-v1 serve-v2 test-v2

v1: web
v2 site: index.html
run-v1: v2
	open pazaak-v1/index.html
run-v2: v2
	open index.html

PWA_FILES := manifest.webmanifest sw.js icon-180.png icon-192.png icon-512.png
SITE_FILES := assets/social-preview.jpg index.html pazaak-v1/index.html $(PWA_FILES)
V2_OUTPUTS := pazaak-v1/index.html $(PWA_FILES) $(addprefix _site/,$(SITE_FILES)) Pazaak-V2.zip
ifneq ($(words $(wildcard $(V2_OUTPUTS))),$(words $(V2_OUTPUTS)))
.PHONY: index.html
endif
index.html: $(HTML) assets/social-preview.jpg v2/manifest.webmanifest v2/sw.js v2/icon.svg v2/build.py v2/page.html v2/style.css v2/app.js v2/icons.js v2/assets/lounge.png v2/assets/Smuggler's\ Moon.mp3 $(wildcard recovery/bitmaps/NPC_*.bmp) recovery/bitmaps/PLR_AVAT_01.bmp
	python3 v2/build.py

serve-v2 serve: v2
	@echo "http://127.0.0.1:$(PORT)/  (Ctrl+C для остановки)"
	@python3 -m http.server "$(PORT)" --bind 127.0.0.1 --directory _site

test-v2: v2
	node v2/test.cjs

.PHONY: test-storage test-pwa
test-storage: v2
	node web/storage-test.cjs
test-pwa: v2
	node v2/pwa-test.cjs

# Pages uses the checked-in, self-contained HTML. Keep CI independent of macOS.
.PHONY: pages test-pages publish
pages:
	python3 scripts/pages.py

test-pages: pages
	node v2/pwa-test.cjs

publish: pages
	bash scripts/publish.sh
