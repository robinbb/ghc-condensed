{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE AllowAmbiguousTypes #-}

module Bug where

import Prelude
import Data.Proxy (Proxy(Proxy))

instance BugClass ((s : sx) :: [r]) where
    bugList = testF @r @s Proxy

class BugClass k where
    bugList :: ()

testF :: forall a (b :: [a]). Proxy b -> ()
testF _ = ()
