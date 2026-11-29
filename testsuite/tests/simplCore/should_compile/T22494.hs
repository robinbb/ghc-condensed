module T22494 where

import Data.Bool (Bool(False, True))
import Prelude (error)

-- After simplification we should get foo more or less as-is
-- and not
--     lvl = error "wombat"
--     foo = case lvl of { ... }

foo = case error "wombat" of { True -> "fred"; False -> "bill" }
