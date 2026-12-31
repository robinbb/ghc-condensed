{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module ShouldCompile where

import Prelude

test :: [a] -- ^ doc1
        -> forall b. (Ord b) => [b] {-^ doc2 -}
        -> forall c. (Num c) => [c] -- ^ doc3
        -> [a]
test xs _ys _zs = xs
