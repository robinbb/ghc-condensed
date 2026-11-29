{-# OPTIONS_GHC -fdefer-type-errors #-}

module T20083 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types (Multiplicity)

ap :: (a -> b) -> a %(m :: Multiplicity) -> b
ap f x = f x

ap2 :: a %1-> ()
ap2 _ = ()
