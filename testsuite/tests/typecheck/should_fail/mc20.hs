
-- Checks that the ordering constraint on the groupWith function is respected

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module ShouldFail where

import Control.Monad.Zip (mzip)

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (groupWith)

data Unorderable = Gnorf | Pinky | Brain

foo = [ ()
      | x <- [Gnorf, Brain]
      , then group by x using groupWith
      ]
