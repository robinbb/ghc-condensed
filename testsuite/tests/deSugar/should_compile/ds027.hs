-- !!! ds027 -- simple instances
--
module ShouldCompile where

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((/=), (==)))

data Foo = Bar | Baz

instance Eq Foo where
  Bar == Baz = True
  Bar /= Baz = False
