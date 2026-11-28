TOP = ../..
include $(TOP)/mk/boilerplate.mk

include $(TOP)/mk/target.mk

# The program sorts the lines of a file. nofib fed it its own sources,
# so any edit to them changed the expected output; the inputs are copies
# of Main.hs and Sort.hs as they were when the expected outputs were
# generated.
FAST_OPTS =  600 sorting-fast.input
NORM_OPTS =  600 sorting-norm.input
SLOW_OPTS = 3000 sorting-norm.input
