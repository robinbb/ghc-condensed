module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- should fail; doesn't with happy 1.8.
f = f where b = f
            c = (b
