{-# LANGUAGE LinearTypes #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Types

f = id :: a %(m n :: Multiplicity) -> a
