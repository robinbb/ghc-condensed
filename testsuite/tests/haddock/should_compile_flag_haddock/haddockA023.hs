{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module ShouldCompile where

import Data.Eq (Eq)

test :: (Eq a) => [a] -- ^ doc1
               -> [a] {-^ doc2 -}
               -> [a] -- ^ doc3
test xs _ys = xs
