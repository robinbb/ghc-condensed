module R where
import Prelude  -- prelude-imports: no dump; list the names by hand
import P  -- p (exposed), q (reexport p:P)
import P2 ()
import Q  -- q (exposed)
data R = R
r = p && q
