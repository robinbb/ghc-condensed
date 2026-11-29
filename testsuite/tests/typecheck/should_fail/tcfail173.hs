{-# LANGUAGE Haskell2010 #-}


module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype (f <.> g) a = Compose (f (g a))
