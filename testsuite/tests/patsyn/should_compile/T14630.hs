{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE RecordWildCards #-}

module T14630 where

import Prelude

pattern Tuple :: a -> b -> (a, b)
pattern Tuple{x, y} = (x, y)

f :: (a, b) -> a
f Tuple{x} = x

g :: (Int, Int) -> Int
g Tuple{..} = x + y
