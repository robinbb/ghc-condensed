{-# LANGUAGE MagicHash #-}
{-# LANGUAGE MonadComprehensions #-}

module RepPolyMcGuard where

import Prelude hiding (return, (>>))
import Control.Monad.Zip (mzip)

import Data.Kind ( Type )
import GHC.Exts

(>>)
  :: forall
        rep
        ( ma :: TYPE rep )
        ( a  :: Type )
        ( mb :: TYPE rep )
        ( mc :: TYPE rep )
  .  ma -> ( a -> mb ) -> mc
(>>) = undefined

guard :: forall rep (a :: TYPE rep) (b :: TYPE rep). a -> b
guard = undefined

return :: forall rep (ma :: TYPE rep). () -> ma
return = undefined

foo :: forall rep (ma :: TYPE rep). () -> ma
foo _ = [ () | undefined ]
