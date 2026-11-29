module QQ where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import Language.Haskell.TH.Quote

myq = QuasiQuoter { quoteExp = \s -> litE $ stringL $ s ++ " world"}
