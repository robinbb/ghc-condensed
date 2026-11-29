module T12686a where

import Prelude  -- prelude-imports: no dump; list the names by hand

x = True

data Bad = MkBad 'x
-- The 'x should be rejected in a civilised way