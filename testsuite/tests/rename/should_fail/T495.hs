-- Regression test for #495

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Prelude (lookup)

-- inlining an undeclared identifier should give error, not panic...
{-# INLINE blarg #-}

-- even if the identifier is imported in the Prelude...
{-# INLINE lookup #-}
