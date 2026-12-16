module QQ where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import Language.Haskell.TH.Quote

myq = QuasiQuoter { quoteExp = \s -> litE $ stringL $ s ++ " world"
                  , quotePat = error "myq: no pattern quotes"
                  , quoteType = error "myq: no type quotes"
                  , quoteDec = error "myq: no declaration quotes"
                  }
