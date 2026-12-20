SHELL := /bin/bash
.DEFAULT_GOAL := help

HOST      ?=
ARGS      ?=
INVENTORY ?= inventory/local
EXAMPLE   := inventory/example

VAULT_PASS := .vault_pass
VAULT_FILE := $(INVENTORY)/group_vars/hysteria2/vault.yml
VAULT_ARGS := $(if $(wildcard $(VAULT_PASS)),--vault-password-file $(VAULT_PASS),)

LIMIT := $(if $(HOST),--limit $(HOST),)
PLAY  := ansible-playbook -i $(INVENTORY) $(VAULT_ARGS) $(LIMIT) $(ARGS)

.PHONY: help init need-inventory deps vault-init vault-encrypt vault-edit vault-view vault-rekey check ping provision \
        deploy-hysteria destroy-hysteria hysteria-uri deploy-vless destroy-vless vless-uri deploy-amnezia

help: ## Показать цели
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk -F':.*?## ' '{printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'
	@echo
	@echo "  HOST=<host|group>  ограничить хосты, ARGS='...' доп. аргументы ansible-playbook"
	@echo "  INVENTORY=<path>   инвентарь (по умолчанию $(INVENTORY))"

init: ## Создать локальный инвентарь из примера и секреты
	@if [ -e $(INVENTORY)/hosts.yml ]; then \
		echo "$(INVENTORY) уже есть, не трогаю"; \
	else \
		mkdir -p $(INVENTORY); \
		cp -rn $(EXAMPLE)/. $(INVENTORY)/; \
		find $(INVENTORY) -name '*.example' -delete; \
		echo "создан $(INVENTORY) — впиши свои хосты в $(INVENTORY)/hosts.yml"; \
	fi
	@$(MAKE) --no-print-directory vault-init

need-inventory:
	@[ -e $(INVENTORY)/hosts.yml ] || { echo "нет $(INVENTORY)/hosts.yml — сначала make init"; exit 1; }

deps: ## Поставить коллекции Ansible
	ansible-galaxy collection install -r requirements.yml

vault-init: need-inventory ## Создать пароль vault и секреты (если их нет)
	@if [ ! -f $(VAULT_PASS) ]; then \
		umask 077; openssl rand -base64 48 > $(VAULT_PASS); \
		echo "создан $(VAULT_PASS) — сохрани его в менеджер паролей"; \
	fi
	@if [ ! -f $(VAULT_FILE) ]; then \
		umask 077; \
		printf -- '---\nvault_hysteria2_auth_password: "%s"\nvault_hysteria2_obfs_password: "%s"\n' \
			"$$(openssl rand -base64 32 | tr '+/' '-_' | tr -d '=\n')" \
			"$$(openssl rand -base64 32 | tr '+/' '-_' | tr -d '=\n')" > $(VAULT_FILE); \
		ansible-vault encrypt --vault-password-file $(VAULT_PASS) $(VAULT_FILE); \
	else echo "$(VAULT_FILE) уже есть"; fi

vault-encrypt: need-inventory ## Зашифровать vault.yml, заполненный вручную
	ansible-vault encrypt $(VAULT_ARGS) $(VAULT_FILE)

vault-edit: need-inventory ## Редактировать секреты
	ansible-vault edit $(VAULT_ARGS) $(VAULT_FILE)

vault-view: need-inventory ## Показать секреты
	ansible-vault view $(VAULT_ARGS) $(VAULT_FILE)

vault-rekey: need-inventory ## Сменить пароль vault и перешифровать секреты
	@umask 077; openssl rand -base64 48 > $(VAULT_PASS).new
	ansible-vault rekey $(VAULT_ARGS) --new-vault-password-file $(VAULT_PASS).new $(VAULT_FILE)
	mv $(VAULT_PASS).new $(VAULT_PASS)

check: ## Syntax-check плейбуков (+ ansible-lint, если установлен)
	@for p in playbooks/*.yml; do ansible-playbook -i $(EXAMPLE) --syntax-check $$p || exit 1; done
	@if command -v ansible-lint >/dev/null; then ansible-lint; else echo "ansible-lint не установлен, пропускаю"; fi

ping: need-inventory ## Проверить доступность хостов
	ansible all -i $(INVENTORY) $(VAULT_ARGS) -m ping $(LIMIT)

provision: deploy-hysteria deploy-vless ## Развернуть всё, что реализовано

deploy-hysteria: need-inventory ## Развернуть hysteria2
	$(PLAY) playbooks/hysteria2.yml

destroy-hysteria: need-inventory ## Удалить hysteria2 (нужно CONFIRM=yes)
	@[ "$(CONFIRM)" = "yes" ] || { echo "удаление: make destroy-hysteria CONFIRM=yes [HOST=...]"; exit 1; }
	$(PLAY) playbooks/hysteria2.yml -e hysteria2_state=absent

hysteria-uri: need-inventory ## Вывести клиентскую ссылку hysteria2://
	$(PLAY) playbooks/hysteria2.yml --tags uri

deploy-amnezia: ## (не реализовано)
	@echo "роль amneziawg3 ещё не готова"; exit 1

deploy-vless: need-inventory ## Развернуть VLESS + Reality
	$(PLAY) playbooks/vless.yml

destroy-vless: need-inventory ## Удалить VLESS (нужно CONFIRM=yes)
	@[ "$(CONFIRM)" = "yes" ] || { echo "удаление: make destroy-vless CONFIRM=yes [HOST=...]"; exit 1; }
	$(PLAY) playbooks/vless.yml -e vless_state=absent

vless-uri: need-inventory ## Вывести клиентскую ссылку vless://
	$(PLAY) playbooks/vless.yml --tags uri
