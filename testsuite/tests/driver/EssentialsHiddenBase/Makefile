TOP=../../..
include $(TOP)/mk/boilerplate.mk
include $(TOP)/mk/test.mk

# See (Essentials3) in Note [Finding GHC.Essentials] in GHC.Builtin.

HIDE = -package-env=- -package-db db -hide-all-packages -v0

# $(call register,NAME,MODULE,DEPENDS)
define register
	printf 'name: %s\nversion: 1\nid: %s-1\nkey: %s-1\nabi: x\nexposed: True\nexposed-modules: %s\nimport-dirs: $${pkgroot}/%s\ndepends: %s\n' \
	  $(1) $(1) $(1) $(2) $(1) "$(3)" > $(1).conf
	'$(GHC_PKG)' -v0 --package-db=db register $(1).conf
endef

EssentialsHiddenBase:
	'$(GHC_PKG)' init db
	'$(TEST_HC)' $(TEST_HC_OPTS) $(HIDE) -package base -this-unit-id p-1 -c p/P.hs
	$(call register,p,P,$(shell '$(GHC_PKG)' field base id --simple-output))
	'$(TEST_HC)' $(TEST_HC_OPTS) $(HIDE) -frebindable-known-names -this-unit-id r-1 -c r/R.hs
	$(call register,r,R,)
	# The program compiles, links and runs.
	'$(TEST_HC)' $(TEST_HC_OPTS) $(HIDE) -package p --make Main.hs -o main
	./main
	# A user-written import of a module of base is refused.
	! '$(TEST_HC)' $(TEST_HC_OPTS) $(HIDE) -package p -c UserImport.hs 2> user.err
	grep -o 'GHC-[0-9]*\|member of the hidden package' user.err
	# Without a dependency on base there is no GHC.Essentials.
	! '$(TEST_HC)' $(TEST_HC_OPTS) $(HIDE) -package r -c NoBase.hs 2> nobase.err
	grep -o 'GHC-[0-9]*' nobase.err
