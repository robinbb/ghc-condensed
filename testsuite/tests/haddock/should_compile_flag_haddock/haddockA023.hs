{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module ShouldCompile where

import Prelude

test :: (Eq a) => [a] -- ^ doc1
               -> [a] {-^ doc2 -}
               -> [a] -- ^ doc3
test xs _ys = xs
