module ExportWarnings_aux (
    {-# WARNING "warn" #-} x, 
    {-# WARNING in "x-custom" ["is", "deprecated"] #-} S(S1), 
  ) where
import ExportWarnings_base (x)
import Data.Bool (Bool(True, False))
import Data.Eq (Eq((==)))

data S = S1 | S2

-- S2 stays unexported; this instance uses it (an unused name is an error here).
instance Eq S where
  S1 == S1 = True
  S2 == S2 = True
  _ == _ = False
