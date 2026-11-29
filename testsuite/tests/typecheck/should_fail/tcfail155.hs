{-# LANGUAGE GADTs #-}

-- Data type returns the wrong type

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where
     P :: L1 -> L2

data L1 = L1
data L2 = L2
