{-# LANGUAGE MagicHash #-}
{-# LANGUAGE MonadComprehensions #-}

module RepPolyMcBody where

import Data.Eq ((==))
import Control.Monad (fail, fmap, (>>=))
import Control.Monad.Zip (mzip)
import Prelude (fromInteger, fromRational, negate)

import Data.Kind ( Type )
import GHC.Exts
import Prelude ( Bool(..), undefined )

(>>)
  :: forall
        rep
        ( ma :: TYPE rep )
        ( a  :: Type )
        ( mb :: TYPE rep )
        ( mc :: TYPE rep )
  .  ma -> ( a -> mb ) -> mc
(>>) = undefined

guard :: forall rep (b :: TYPE rep). Bool -> b
guard = undefined

return :: forall rep (ma :: TYPE rep). () -> ma
return = undefined

foo :: forall rep (ma :: TYPE rep). () -> ma
foo _ = [ () | True ]
