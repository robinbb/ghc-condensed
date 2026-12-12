
module RepPolyDoBind where

import Data.Eq ((==))
import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Kind ( Type)
import GHC.Exts
import Prelude ( undefined )

(>>=)
  :: forall
        rep
        ( ma :: TYPE rep )
        ( a  :: Type )
        ( mb :: TYPE rep )
        ( mc :: TYPE rep )
  .  ma -> ( a -> mb ) -> mc
(>>=) = undefined

return :: forall rep (ma :: TYPE rep). () -> ma
return = undefined

foo :: forall rep (ma :: TYPE rep). () -> ma
foo _ = do
  _a <- undefined
  return ()
