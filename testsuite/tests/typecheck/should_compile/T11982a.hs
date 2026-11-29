{-# LANGUAGE MonadComprehensions #-}

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo xs ys = [ (f y True, f x 'c')
            | let f _ z = z, x <- xs
            | y <- ys ]
