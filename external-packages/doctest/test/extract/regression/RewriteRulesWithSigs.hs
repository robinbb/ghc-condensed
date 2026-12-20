module RewriteRulesWithSigs (foo) where

import Data.List (
                  map,
                  (++))
import Data.Int (Int)
import Prelude (
                Num(fromInteger))

{-# RULES "map/append" forall f (xs :: [Int])  ys. map f (xs ++ ys) = map f xs ++ map f ys #-}

-- | doc for foo
foo :: Int
foo = 23
