{-# LANGUAGE Haskell2010 #-}
module T5820 where
import Prelude (error)
import Data.Eq (Eq((==)))
data Foo = Foo
instance Eq Foo where
  (==) = error "==: not implemented"
