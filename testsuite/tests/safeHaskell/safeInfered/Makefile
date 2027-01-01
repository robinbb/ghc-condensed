TOP=../../..
include $(TOP)/mk/boilerplate.mk
include $(TOP)/mk/test.mk

# The mark of the hs-boot file alone changes, from the module's to another. The
# module must be compiled again, and then fails.
.PHONY: BootSafety03
BootSafety03:
	'$(TEST_HC)' $(TEST_HC_OPTS) --make BootSafety03.hs
	sleep 1
	sed 's/Trustworthy/Safe/' BootSafety03.hs-boot > changed
	mv changed BootSafety03.hs-boot
	! '$(TEST_HC)' $(TEST_HC_OPTS) --make BootSafety03.hs
