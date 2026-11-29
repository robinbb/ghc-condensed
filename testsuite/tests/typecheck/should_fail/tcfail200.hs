{-# LANGUAGE MagicHash #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f = let x = ( 1#, 'c' ) in x
