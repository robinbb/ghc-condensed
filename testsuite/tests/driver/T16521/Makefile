TOP=../../..
include $(TOP)/mk/boilerplate.mk
include $(TOP)/mk/test.mk

# A.hs includes processFlags.h from the process package's include-dirs
# and imports nothing from it, so the unused-package check is turned off.
T16521 :
	rm -f Makefile.out
	'$(TEST_HC)' $(TEST_HC_OPTS) -package process -Wno-unused-packages -M -include-cpp-deps -dep-suffix "" -dep-makefile Makefile1.out A.hs 2>&1 > /dev/null
	'$(TEST_HC)' $(TEST_HC_OPTS) -package process -Wno-unused-packages -M -include-cpp-deps -dep-suffix "" -dep-suffix "_" -dep-makefile Makefile2.out A.hs 2>&1 > /dev/null
	./check.sh