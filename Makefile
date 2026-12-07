# Makefile для goshell-android (корень репозитория).
# Здесь — только команды разработки шаблона. У приложений свой Makefile.

.PHONY: demo demo2 apk install clean help

DEMO_APP ?= demo

help:
	@echo "make demo      - создать ~/gowrk/$(DEMO_APP) из template, собрать APK, открыть"
	@echo "make demo DEMO_APP=foo - то же, но имя foo"
	@echo "make clean     - удалить ~/gowrk/$(DEMO_APP)"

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
