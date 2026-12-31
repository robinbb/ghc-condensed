{-# LANGUAGE Haskell2010 #-}
module T5820 where
import Prelude
data Foo = Foo
instance Eq Foo where
  (==) = error "==: not implemented"
