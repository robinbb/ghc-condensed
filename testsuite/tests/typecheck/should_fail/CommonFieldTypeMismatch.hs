module CommonFieldTypeMismatch where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A =
  A1 { fld :: Int }
  |
  A2 { fld :: String }
