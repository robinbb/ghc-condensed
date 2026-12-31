-- Tests that when the StaticPointers extension is not enabled
-- the static identifier can be used as a regular Haskell
-- identifier.
module RdrNoStaticPointers01 where

import Prelude

f :: Int -> Int
f static = static
