{-# LANGUAGE Haskell2010 #-}

module T10899 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type F a
  type F a = forall m. m a
