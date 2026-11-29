{-# LANGUAGE Haskell2010 #-}
module T5820 where
import Data.Eq (Eq)
data Foo = Foo
instance Eq Foo
