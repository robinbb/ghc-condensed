{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module ShouldCompile where

import Data.Ord (Ord)
import Prelude (Num)

test :: [a] -- ^ doc1
        -> forall b. (Ord b) => [b] {-^ doc2 -}
        -> forall c. (Num c) => [c] -- ^ doc3
        -> [a]
test xs _ys _zs = xs
