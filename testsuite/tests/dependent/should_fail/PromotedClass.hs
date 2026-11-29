{-# LANGUAGE GADTs #-}

module PromotedClass where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

data X a where
  MkX :: Show a => a -> X a

foo :: Proxy ('MkX 'True)
foo = Proxy
