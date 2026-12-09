module A where

import Prelude (error)
import Data.Function ((.))

import Language.Haskell.TH
import Language.Haskell.TH.Quote

aquoter :: QuasiQuoter
aquoter = QuasiQuoter { quoteType = conT . mkName
                      , quoteExp = error "aquoter: not an expression quoter"
                      , quotePat = error "aquoter: not a pattern quoter"
                      , quoteDec = error "aquoter: not a declaration quoter" }
