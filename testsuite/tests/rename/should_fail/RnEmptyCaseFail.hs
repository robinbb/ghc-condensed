{-# LANGUAGE NoEmptyCase #-}
module RnEmptyCaseFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f = case () of

g = \case

h = \cases
