TOP = ../../..
include $(TOP)/mk/boilerplate.mk

SRC_HC_OPTS += -H80M

# The sources include Fast2haskell.hs from the parent directory (the
# testsuite copies it beside them).
SRC_HC_OPTS += -I..

include $(TOP)/mk/target.mk

FAST_OPTS =  1
NORM_OPTS =  8
SLOW_OPTS = 40

