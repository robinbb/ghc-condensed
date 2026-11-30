{-# LANGUAGE MagicHash #-}

module RepPolyRightSection where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

import GHC.Exts

g :: forall r (a :: TYPE r) b. a -> b -> a
g = undefined

test2 :: forall r (a :: TYPE r). a -> a
test2 = ( `g` undefined )
