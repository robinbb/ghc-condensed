{-# LANGUAGE DeriveFunctor      #-}

module T11148 where

import Prelude

data family G a b c d
data instance G Int _ Float _ = G deriving Functor

data family H a b c d
data instance H [b] b _ _ = H deriving Functor
