{-# LANGUAGE Haskell2010 #-}
module T19109 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Functor.Identity

f (Identity @Int x) = x
