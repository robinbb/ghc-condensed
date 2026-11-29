module T3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.TypeLits

f :: TypeError (Text "This is a type error")
f = undefined
