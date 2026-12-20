module Example where

-- |
-- >>> foo
-- 23
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

foo = 23

-- |
-- >>> bar
-- 42
bar = 42
