module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import F


foo :: Exp
foo = LitE (StringL "foo")
