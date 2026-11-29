{-# LANGUAGE GADTs, TypeOperators #-}
module T15209 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foo :: a ~# Int -> ()
foo = ()
