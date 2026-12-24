module IPRestrictedWithDict where

import Prelude (fromInteger)
import Data.Int (Int)
import GHC.Exts (withDict)
import GHC.Internal.Classes.IP (IP(ip))

-- withDict binds no constraint of the IP class other than HasCallStack
-- and HasExceptionContext, so implicit parameters cannot come back
-- through it.
h :: Int
h = withDict @(IP "x" Int) (3 :: Int) (ip @"x")
