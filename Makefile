# Makefile для goRO (goshell Read-Only, корень репозитория).
# Здесь — только команды разработки шаблона. У приложений свой Makefile.

.PHONY: demo demo2 apk install clean help tests test-py test-go

DEMO_APP ?= demo_ro

help:
	@echo "make demo      - создать ~/gowrk/$(DEMO_APP) из template, собрать APK, открыть"
	@echo "make demo DEMO_APP=foo - то же, но имя foo"
	@echo "make clean     - удалить ~/gowrk/$(DEMO_APP)"
	@echo "make test-py    - Python REST API тесты (без APK)"
	@echo "make test-go    - Go REST API тесты (без APK)"

demo:
	@if [ -e "$(HOME)/gowrk/$(DEMO_APP)" ]; then \
		echo "[!] $(HOME)/gowrk/$(DEMO_APP) уже существует"; \
		echo "    удали: rm -rf $(HOME)/gowrk/$(DEMO_APP)"; \
		exit 1; \
	fi
	./scripts/init.sh $(DEMO_APP)
	$(MAKE) -C "$(HOME)/gowrk/$(DEMO_APP)" apk
	termux-open "$(HOME)/gowrk/$(DEMO_APP)/build/$(DEMO_APP).apk"

demo2: DEMO_APP = demo2
demo2: demo

clean:
	rm -rf "$(HOME)/gowrk/$(DEMO_APP)"

# --- CLI tests (run against real Go server, no APK) ---

tests: test-py test-go

test-py:
	rm -rf "$(HOME)/gowrk/test_app"
	./scripts/init.sh test_app
	cd "$(HOME)/gowrk/test_app/go" && go build -o server_bin ./cmd/server
	cd "$(HOME)/gowrk/test_app/go" && ./server_bin -port 8333 -token secret123 -root "$(HOME)/gowrk/test_app/content" & echo $$! > "$(HOME)/gowrk/test_app/go/server.pid"
	sleep 1
	python3 ./tests/test_api.py 8333 secret123 || (kill $$(cat "$(HOME)/gowrk/test_app/go/server.pid") 2>/dev/null; exit 1)
	kill $$(cat "$(HOME)/gowrk/test_app/go/server.pid") 2>/dev/null || true
	rm -f "$(HOME)/gowrk/test_app/go/server.pid"

test-go:
	rm -rf "$(HOME)/gowrk/test_app"
	./scripts/init.sh test_app
	cd "$(HOME)/gowrk/test_app/go" && go build -o server_bin ./cmd/server
	cd "$(HOME)/gowrk/test_app/go" && ./server_bin -port 8333 -token secret123 -root "$(HOME)/gowrk/test_app/content" & echo $$! > "$(HOME)/gowrk/test_app/go/server.pid"
	sleep 1
	cd tests/test_api_go && go run . -port 8333 -token secret123 || (kill $$(cat "$(HOME)/gowrk/test_app/go/server.pid") 2>/dev/null; exit 1)
	kill $$(cat "$(HOME)/gowrk/test_app/go/server.pid") 2>/dev/null || true
	rm -f "$(HOME)/gowrk/test_app/go/server.pid"
