-- !!! test parse errors due to tokens inserted by layout

-- used to report "Parse error on input `'" in 4.04pl0.

import Prelude  -- prelude-imports: no dump; list the names by hand
main = let
        f = (a,
        g = 1
        in f

