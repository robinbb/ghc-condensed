TOP=../../..
include $(TOP)/mk/boilerplate.mk
include $(TOP)/mk/test.mk

test_pe = test-package-environment
test_lib = containers

# A package an environment file exposes is never reported unused
# (every package of a project is in such a file), so the count is 0.
T18125:
	"$(GHC_PKG)" field base id --simple-output >  $(test_pe)
	"$(GHC_PKG)" field $(test_lib) id --simple-outpu >> $(test_pe)
	"$(TEST_HC)" $(TEST_HC_OPTS) -package-env $(test_pe) T18125.hs > out 2>&1 || true
	C=`grep -c "$(test_lib)" out` ; \
	if [ $$C != "0" ]; then false; fi
