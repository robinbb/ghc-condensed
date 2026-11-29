{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInADT2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a = Foo { get :: Either _ a }
