{-# LANGUAGE DeriveFunctor#-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Event a b = Event a deriving (Functor)

newtype F f = F (f (F f))

data EventF a = EventF (F (Event a)) deriving (Functor)
