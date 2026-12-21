module R(y) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import A (x)
import B (z)
-- q is depended on for its instantiation with impl
import M ()
y = x && z