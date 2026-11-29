{-# LANGUAGE ImpredicativeTypes #-}
module T18714 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

type Id a = a

type F = Id (Any :: forall a. Show a => a -> a)
