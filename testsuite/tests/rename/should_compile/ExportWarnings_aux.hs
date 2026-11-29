module ExportWarnings_aux (
    {-# WARNING "warn" #-} x, 
    {-# WARNING in "x-custom" ["is", "deprecated"] #-} S(S1), 
  ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import ExportWarnings_base (x)

data S = S1 | S2