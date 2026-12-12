-- Checks that the correct type is used checking the using clause of the group

{-# OPTIONS_GHC -XTransformListComp #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Unorderable = Gnorf | Pinky | Brain

foo = [ ()
      | _x <- [Gnorf, Brain]
      , then group using take 5
      ]
