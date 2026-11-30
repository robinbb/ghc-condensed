{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE AllowAmbiguousTypes #-}

module Bug where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined, type (~))

instance BugClass ((s : sx) :: [r]) where
    bugList = testF @r @s

class BugClass k where
    bugList :: ()

testF :: forall a (b :: [a]). ()
testF = ()
