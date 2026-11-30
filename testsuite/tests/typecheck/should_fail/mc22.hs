-- Checks that the types of the old binder and the binder 
-- implicitly introduced by grouping are linked

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module ShouldFail where

import Control.Monad.Zip (mzip)

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = [ x + 1
      | x <- ["Hello", "World"]
      , then group using take 5
      ]
