-- !!! Test line numbers in presence of string gaps.

import Prelude  -- prelude-imports: no dump; list the names by hand
main = print "a\
             \b\
             \c"

wibble = = -- this is a parse error on line 7
