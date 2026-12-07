-- !!! ds027 -- simple instances
--
module ShouldCompile where

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((/=), (==)))
import Prelude (error)

data Foo = Bar | Baz

instance Eq Foo where
  Bar == Baz = True
  _ == _ = error "==: unexpected arguments"
  Bar /= Baz = False
  _ /= _ = error "/=: unexpected arguments"
