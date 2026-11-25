# Fixit monorepo tasks. Run `make help`.
DB_URL ?= postgresql://postgres:postgres@127.0.0.1:54322/postgres

.PHONY: help get gen analyze test db-check reset-demo

help:
	@echo "get         flutter pub get for the whole workspace"
	@echo "gen         regenerate l10n + freezed/json code in fixit_core"
	@echo "analyze     flutter analyze every package"
	@echo "test        run all Flutter tests"
	@echo "db-check    run SQL checks against the local Supabase DB"
	@echo "reset-demo  reset the local DB to the demo seed (before each user-test session)"

get:
	flutter pub get

gen:
	cd packages/fixit_core && flutter gen-l10n && dart run build_runner build

analyze:
	cd packages/fixit_core && flutter analyze
	cd apps/fixit_app && flutter analyze
	cd apps/fixit_admin && flutter analyze

test:
	cd packages/fixit_core && flutter test
	cd apps/fixit_app && flutter test
	cd apps/fixit_admin && flutter test

db-check:
	psql "$(DB_URL)" -v ON_ERROR_STOP=1 -q -f supabase/tests/p1_checks.sql
	psql "$(DB_URL)" -v ON_ERROR_STOP=1 -q -f supabase/tests/push_checks.sql

reset-demo:
	supabase db reset
