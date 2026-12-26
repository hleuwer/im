# Installation items
SHELL=/bin/bash
APPS = $(shell cat apps.list)
SLIBS = $(shell cat slib.list)
DLIBS = $(shell cat dlib.list)
INCS = $(shell cat inc.list)

# Install destinations
INSTALL_DIR = /usr/local
INSTALL_BINDIR = $(INSTALL_DIR)/bin
INSTALL_LIBDIR = $(INSTALL_DIR)/lib
INSTALL_MODDIR = $(INSTALL_DIR)/lib/lua
INSTALL_INCDIR = $(INSTALL_DIR)/include
INSTALL_LUADIR = $(INSTALL_DIR)/share/lua

MODEXT = so
DLIBEXT = $(TEC_DYLIB_EXT)

.PHONY: do_all

do_all:
	@$(MAKE) --no-print-directory -C ./src/ do_all

tecmake.mk: tecmake_init
	@echo "Creating tecmake.mk ..."
	./tecmake_init --make > tecmake.mk

info:
	@echo ''; echo 'Tecmake: System Info'
	@echo 'TEC_SYSNAME = $(TEC_SYSNAME)'
	@echo 'TEC_SYSVERSION = $(TEC_SYSVERSION)'
	@echo 'TEC_SYSMINOR = $(TEC_SYSMINOR)'
	@echo 'TEC_SYSARCH = $(TEC_SYSARCH)'
	@echo 'TEC_UNAME = $(TEC_UNAME)'
	@echo 'TEC_DYLIB_EXT = $(TEC_DYLIB_EXT)'
	@echo 'DLIBEXT = $(DLIBEXT)'

sysinfo:
	@cd ./src && $(MAKE) -f ../tecmake.mak sysinfo

.PHONY: clean install install-app install-slib install-dlib install-mod uninstall install-list install-inc install-macos

clean:
	rm -rf obj lib

install: install-slib install-dlib install-mod install-inc

install-inc: inc.list
	@echo "Installing headers ..."
:	@mkdir -p $(INSTALL_INCDIR)/cd
	@for i in $(INCS); do cp -f include/$$i $(INSTALL_INCDIR)/cd; done

install-app: apps.list
	@echo "Installing applications ..."
	@for i in $(APPS); do cp -f $$i $(INSTALL_BINDIR); done

install-slib: slib.list
	@echo "Installing static libraries ..."
	@for i in $(SLIBS); do cp -f $$i $(INSTALL_LIBDIR); done

install-dlib: dlib.list
	@echo "Installing dynamic libraries ..."
	@for i in $(DLIBS); do cp -f $$i $(INSTALL_LIBDIR); done

install-mod: mods52.list mods53.list
	@echo "Installing Lua modules ..."
#	@mkdir -p $(INSTALL_MODDIR)/5.1
#	@for i in $(shell cat mods51.list); do \
#		cp -f lib/$(TEC_UNAME)/Lua51/lib$$i $(INSTALL_LIBDIR)/lib$$i; \
#		ln -f -s $(INSTALL_LIBDIR)/lib$$i $(INSTALL_MODDIR)/5.1/$$i; \
#	done
	@mkdir -p $(INSTALL_MODDIR)/5.2
	@for i in $(shell cat mods52.list); do \
		echo "mod: "$$i.$(DLIBEXT) \
		cp -f lib/$(TEC_UNAME)/Lua52/lib$$i.$(DLIBEXT) $(INSTALL_LIBDIR)/lib$$i.$(DLIBEXT); \
		ln -f -s $(INSTALL_LIBDIR)/lib$$i.$(DLIBEXT) $(INSTALL_MODDIR)/5.2/$$i.$(MODEXT); \
	done
	@mkdir -p $(INSTALL_MODDIR)/5.3
	@for i in $(shell cat mods53.list); do \
		cp -f lib/$(TEC_UNAME)/Lua53/lib$$i.$(DLIBEXT) $(INSTALL_LIBDIR)/lib$$i.$(DLIBEXT); \
		ln -f -s $(INSTALL_LIBDIR)/lib$$i.$(DLIBEXT) $(INSTALL_MODDIR)/5.3/$$i.$(MODEXT); \
	done
	@mkdir -p $(INSTALL_MODDIR)/5.4
	@for i in $(shell cat mods54.list); do \
		cp -f lib/$(TEC_UNAME)/Lua54/lib$$i.$(DLIBEXT) $(INSTALL_LIBDIR)/lib$$i.$(DLIBEXT); \
		ln -f -s $(INSTALL_LIBDIR)/lib$$i.$(DLIBEXT) $(INSTALL_MODDIR)/5.4/$$i.$(MODEXT); \
	done


install-list:
	@echo "Generating installation item lists ..."
	@ls include > inc.list
ifeq (Linux, $(TEC_SYSNAME))
	@find . -name "*.so" > dlib.list
endif
ifeq (MacOS, $(TEC_SYSNAME))
	@find . -name "*.dylib" > dlib.list
endif
#	@cd lib/$(TEC_UNAME)/Lua51 && ls *.so | sed  s/lib//1 > ../../../mods51.list
	@cd lib/$(TEC_UNAME)/Lua52 && ls *.$(DLIBEXT) | sed  s/lib//1 | sed s/\.$(DLIBEXT)//1 > ../../../mods52.list
	@cd lib/$(TEC_UNAME)/Lua53 && ls *.$(DLIBEXT) | sed  s/lib//1 | sed s/\.$(DLIBEXT)//1 > ../../../mods53.list
	@cd lib/$(TEC_UNAME)/Lua54 && ls *.$(DLIBEXT) | sed  s/lib//1 | sed s/\.$(DLIBEXT)//1 > ../../../mods54.list
	@find . -name "*.a" > slib.list
	@echo > apps.list
#	@find bin/$(TEC_UNAME) -type f > apps.list

uninstall-app:
	@for i in $(APPS); do rm $(INSTALL_BINDIR)/`basename $$i`; done

uninstall-slib:
	@for i in $(SLIBS); do rm $(INSTALL_LIBDIR)/`basename $$i`; done

uninstall-dlib:
	@for i in $(DLIBS); do rm $(INSTALL_LIBDIR)/`basename $$i`; done

uninstall-mod:
	#@for i in $(shell cat mods51.list); do rm $(INSTALL_MODDIR)/5.1/$$i $(INSTALL_LIBDIR)/lib$$i; done
	@for i in $(shell cat mods52.list); do rm $(INSTALL_MODDIR)/5.2/$$i $(INSTALL_LIBDIR)/lib$$i; done
	@for i in $(shell cat mods53.list); do rm $(INSTALL_MODDIR)/5.3/$$i $(INSTALL_LIBDIR)/lib$$i; done
	@for i in $(shell cat mods54.list); do rm $(INSTALL_MODDIR)/5.3/$$i $(INSTALL_LIBDIR)/lib$$i; done

install-macos:
	@cp macos/macos5.2.lua $(INSTALL_LUADIR)/5.2
	@cp macos/macos5.3.lua $(INSTALL_LUADIR)/5.3
	@cp macos/macos5.4.lua $(INSTALL_LUADIR)/5.4

uninstall-macos:
	@rm $(INSTALL_LUADIR)/5.2/macos5.2.Lua
	@rm $(INSTALL_LUADIR)/5.3/macos5.3.Lua
	@rm $(INSTALL_LUADIR)/5.4/macos5.4.Lua

-include tecmake.mk
