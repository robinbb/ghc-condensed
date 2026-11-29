module WarnMinimalFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

global :: Int
global = 0

class Foo a where
  local :: a
  {-# MINIMAL global #-}
