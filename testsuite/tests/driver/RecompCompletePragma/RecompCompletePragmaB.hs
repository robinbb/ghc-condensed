module RecompCompletePragmaB where

import Prelude (fromInteger)

import Data.Bool (Bool(True))

import RecompCompletePragmaA

-- Update through the pattern synonyms' fields from A: the update can
-- fail unless a COMPLETE pragma says the synonym covers T
usePattern :: T -> T
usePattern r = r { pf = 0 }

usePattern2 :: T -> T
usePattern2 r = r { qf = True }
