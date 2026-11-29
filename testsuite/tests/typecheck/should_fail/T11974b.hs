{-# LANGUAGE ExtendedDefaultRules #-}

module T11974b where

import Prelude  -- prelude-imports: no dump; list the names by hand

default (Either, Monad, [], Maybe, Either Bool, Integer, Double, Blah)

data Blah
