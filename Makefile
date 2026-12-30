SHELL := /usr/bin/env bash

.PHONY: help validate lint test routes up down clean

help:
	@echo "Available commands:"
	@echo "  make validate  - Validate YAML configs, alert rules, and k8s manifests"
	@echo "  make lint      - Run Python and shell syntax checks"
	@echo "  make test      - Execute automated test suite"
	@echo "  make routes    - Run amtool check-config and routing tests"
	@echo "  make up        - Start local Alertmanager stack"
	@echo "  make down      - Stop local Alertmanager stack"
	@echo "  make clean     - Clean temporary Python cache files"

validate:
	python3 -c "import glob, yaml; files = ['alertmanager.yml', 'inhibit_rules.yml', 'alert.rules.yml', 'docker-compose.yml', '.github/workflows/ci.yml'] + glob.glob('k8s/*.yaml'); [list(yaml.safe_load_all(open(f))) for f in files]; print(f'Validated {len(files)} YAML files.')"

lint:
	python3 -m py_compile tests/test_validation.py
	bash -n scripts/healthcheck.sh scripts/test_routing.sh

test:
	python3 -m pytest -v

routes:
	bash scripts/test_routing.sh alertmanager.yml

up:
	docker compose up -d

down:
	docker compose down

clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -exec rm -rf {} +
