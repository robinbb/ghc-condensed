-- |
-- Here we reexport definitions of tasty-bench
module Bench
  ( whnf
  , nf
  , nfIO
  , whnfIO
  , bench
  , bgroup
  , defaultMain
  , benchIngredients
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty.Bench
