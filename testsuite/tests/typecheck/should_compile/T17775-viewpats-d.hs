{-# LANGUAGE ViewPatterns #-}

module ViewPats where

import Prelude  -- prelude-imports: no dump; list the names by hand

ex6 :: forall a. a -> a -> Int -> Eq a => Bool
-- Reject. Needs (const (bla :: Bool)) :: Int -> Eq a => Bool
ex6 x y = const (x == y)
