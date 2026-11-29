module CommonFieldResultTypeMismatch where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A a where
  A1 :: { fld :: Int } -> A Int
  A2 :: { fld :: Int } -> A Double
