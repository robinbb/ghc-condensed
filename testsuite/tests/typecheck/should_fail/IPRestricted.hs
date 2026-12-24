module IPRestricted where

import Data.Int (Int)
import GHC.Internal.Classes.IP (IP(ip))

-- The IP class admits HasCallStack and HasExceptionContext only:
-- another name, or another payload type, is rejected.
f :: IP "x" Int => Int
f = ip @"x"

g :: IP "callStack" Int => Int
g = ip @"callStack"
