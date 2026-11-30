module T8450 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Either (Either)
import Data.Bool (Bool)
import Data.Function (($))
import Prelude (undefined)

runEffect :: Either Bool r -> r
runEffect = undefined

run :: forall a. a
run = runEffect $ (undefined :: Either a ())

{-
r:=a
Expected: Either Bool a
Actual:   Either a ()
-}
