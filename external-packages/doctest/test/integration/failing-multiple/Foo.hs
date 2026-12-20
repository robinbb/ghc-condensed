module Foo where

import Prelude (
                undefined)

-- | A failing example
--
-- >>> 23
-- 23
--
-- >>> 23
-- 42
--
-- >>> 23
-- 23
-- >>> 23
-- 23
test :: a
test = undefined
