module T16999 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Type
  = TBool
  | TInt
  | (->) Type Type
