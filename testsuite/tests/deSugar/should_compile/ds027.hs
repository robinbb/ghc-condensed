-- !!! ds027 -- simple instances
--
module ShouldCompile where

import Prelude

data Foo = Bar | Baz

instance Eq Foo where
  Bar == Baz = True
  _ == _ = error "==: unexpected arguments"
  Bar /= Baz = False
  _ /= _ = error "/=: unexpected arguments"
