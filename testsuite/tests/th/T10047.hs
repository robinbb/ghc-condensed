module T10047 where

import Prelude (error)

import Language.Haskell.TH
import Language.Haskell.TH.Quote

n = QuasiQuoter { quoteExp = dyn
                , quotePat = error "n: not a pattern quoter"
                , quoteType = error "n: not a type quoter"
                , quoteDec = error "n: not a declaration quoter" }
