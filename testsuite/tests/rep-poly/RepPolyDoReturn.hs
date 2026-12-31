
module RepPolyDoReturn where

import GHC.Exts
import Prelude hiding (return)

return :: forall rep (ma :: TYPE rep). () -> ma
return = undefined

foo :: forall rep (ma :: TYPE rep). () -> ma
foo _ = do
  return ()
