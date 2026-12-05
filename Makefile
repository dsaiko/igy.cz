.PHONY: help setup build dev preview clean deploy login whoami test test-e2e check-token og

# Lokální overrides (CF_ACCOUNT_ID) — mimo git, viz Makefile.local.example.
-include Makefile.local

# Cloudflare Pages projekt. CF_ACCOUNT_ID nastav v Makefile.local.
CF_PROJECT     ?= igy-cz
CF_BRANCH      ?= main
CF_ACCOUNT_ID  ?=
PREVIEW_PORT   ?= 8091
WRANGLER       ?= npx --yes wrangler@latest

# Autentizace přes API token (žádný OAuth / prohlížeč). Token se drží v prostředí
# (např. ~/.bashrc) jako CLOUDFLARE_DEPLOY_API_TOKEN; wrangler čte CLOUDFLARE_API_TOKEN.
# Potřebné oprávnění tokenu: Account → Cloudflare Pages → Edit.
# Token se předává shellovou referencí ($$…), aby ho make při výpisu příkazu
# nerozvinul do terminálu/logu (stejně tak account ID z Makefile.local).
export CF_ACCOUNT_ID
CF_ENV = CLOUDFLARE_API_TOKEN="$$CLOUDFLARE_DEPLOY_API_TOKEN" CLOUDFLARE_ACCOUNT_ID="$$CF_ACCOUNT_ID"

help:
	@echo "igy.cz — I Google You. Dostupné cíle:"
	@echo "  make setup     — npm install (závislosti Astro)"
	@echo "  make build     — astro build → dist/"
	@echo "  make dev       — astro dev (bez CF funkcí; /api/* vrací fallback)"
	@echo "  make preview   — build + wrangler pages dev (S CF funkcemi na http://localhost:$(PREVIEW_PORT))"
	@echo "  make clean     — smaže dist/"
	@echo "  make test      — jednotkové testy (ETag počítadlo návštěv)"
	@echo "  make test-e2e  — build + kontrola stránky v Chrome (CHROME_PATH=…, E2E_OFFLINE=1)"
	@echo "  make og        — přegeneruje public/og.png (náhled pro sdílení odkazu)"
	@echo ""
	@echo "  make whoami    — ověří API token (vypíše Pages projekty účtu)"
	@echo "  make deploy    — build + nasazení na Cloudflare Pages (projekt $(CF_PROJECT))"
	@echo ""
	@echo "Deploy potřebuje v prostředí CLOUDFLARE_DEPLOY_API_TOKEN (API token s oprávněním"
	@echo "Account → Cloudflare Pages → Edit) a CF_ACCOUNT_ID v Makefile.local."
	@echo ""
	@echo "Naživo: https://www.igy.cz  ·  https://$(CF_PROJECT).pages.dev"

node_modules: package.json
	npm install
setup: node_modules

build: node_modules
	npm run build
	@echo "→ dist/ hotové"

dev: node_modules
	npm run dev

# Náhled VČETNĚ Pages Functions (/api/whoami, /api/etag) — geolokace je lokálně
# omezená, ale funkce běží. Vyžaduje předchozí `make build`.
preview: build
	@echo "→ http://localhost:$(PREVIEW_PORT)/  (Ctrl-C ukončí)"
	$(CF_ENV) $(WRANGLER) pages dev dist --port $(PREVIEW_PORT) --compatibility-date=2024-01-01

clean:
	rm -rf dist

test: node_modules
	npm test

test-e2e: build
	npm run test:e2e

og: node_modules
	node scripts/og.mjs

check-token:
	@test -n "$$CLOUDFLARE_DEPLOY_API_TOKEN" || { echo "CLOUDFLARE_DEPLOY_API_TOKEN není nastaven — vytvoř API token (Account → Cloudflare Pages → Edit) a exportuj ho, např. v ~/.bashrc"; exit 1; }
	@test -n "$$CF_ACCOUNT_ID" || { echo "CF_ACCOUNT_ID není nastaven — zkopíruj Makefile.local.example na Makefile.local"; exit 1; }

# OAuth (`wrangler login`) se nepoužívá — deploy jede přes API token.
login:
	@echo "make login se nepoužívá: nastav CLOUDFLARE_DEPLOY_API_TOKEN (viz make help)."
	@exit 1

# `wrangler whoami` s účtovým tokenem (jen Pages Edit) selže na uživatelském
# endpointu, proto token ověřujeme voláním, které deploy skutečně potřebuje.
whoami: check-token
	$(CF_ENV) $(WRANGLER) pages project list

# --- deploy na Cloudflare Pages ---------------------------------------------
# Nahraje dist/ + zkompiluje functions/ + _headers. Vyžaduje CLOUDFLARE_DEPLOY_API_TOKEN.
deploy: check-token build
	@echo "→ Cloudflare Pages: projekt $(CF_PROJECT), branch $(CF_BRANCH)"
	$(CF_ENV) $(WRANGLER) pages deploy dist \
		--project-name $(CF_PROJECT) --branch $(CF_BRANCH) --commit-dirty=true
