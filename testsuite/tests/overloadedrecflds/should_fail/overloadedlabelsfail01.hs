{-# LANGUAGE OverloadedLabels #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.OverloadedLabels (fromLabel)
import Prelude (fromInteger, fromRational, negate)
import Control.Monad (Monad(return))
import Data.Int (Int)
import GHC.OverloadedLabels

-- No instance for (OverloadedLabel "x" t0)
a = #x

-- No instance for (OverloadedLabel "x" Int)
b :: Int
b = #x

-- Could not deduce (OverloadedLabel "y" t) from (OverloadedLabel "x" t)
c :: IsLabel "x" t => t
c = #y

main = return ()
