{-# LANGUAGE Haskell2010 #-}

module RnUnexpectedStandaloneDeriving where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Foo

deriving instance Eq Foo
