{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInADT3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a = Foo { get :: _ => a }
