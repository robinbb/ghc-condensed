{-# LANGUAGE NoFieldSelectors #-}

module T22106_aux where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = MkT { foo :: Int, bar :: Int }
foo = ()
