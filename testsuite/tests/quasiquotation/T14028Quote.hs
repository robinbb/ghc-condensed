module T14028Quote where
import Data.Function ((.))
import Prelude (undefined)
import Language.Haskell.TH
import Language.Haskell.TH.Quote

here :: QuasiQuoter
here = QuasiQuoter { quoteExp  = litE . stringL,
                     quotePat = undefined ,
                     quoteType = undefined,
                     quoteDec = undefined }
