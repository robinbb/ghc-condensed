TOP = ../../..
include $(TOP)/mk/boilerplate.mk

FAST_OPTS =  10000
NORM_OPTS = 100000
SLOW_OPTS = 500000

# The sources include Fast2haskell.hs from the parent directory (the
# testsuite copies it beside them).
SRC_HC_OPTS += -I..

include $(TOP)/mk/target.mk

