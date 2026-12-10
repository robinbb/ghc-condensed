module RecompCompletePragmaB where

import Prelude (fromInteger)

import RecompCompletePragmaA

-- An update through the pattern synonym's field from A: an error unless
-- a COMPLETE pragma says the synonym covers T
usePattern :: T -> T
usePattern r = r { pf = 0 }

-- No signature: the missing-signature warning shows each time this
-- module is recompiled
canary = ()
