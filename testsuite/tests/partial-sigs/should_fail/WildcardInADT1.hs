{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInADT1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a = Foo (Either _ a)
