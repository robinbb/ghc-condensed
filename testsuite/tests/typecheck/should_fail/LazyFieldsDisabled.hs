module LazyFieldsDisabled where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A { lazy :: ~Int }
