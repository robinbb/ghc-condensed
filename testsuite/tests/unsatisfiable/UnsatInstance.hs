
module UnsatInstance where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.TypeError

instance Unsatisfiable (Text "hello")
