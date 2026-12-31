module Spec.ApplicativeDo.ApplicativeDo where

import Prelude

newtype Foo a = Foo a

instance Functor Foo where
  fmap f (Foo a) = Foo (f a)

instance Applicative Foo where
  pure = Foo
  Foo f <*> Foo a = Foo (f a)

root :: Foo Int
root = do
  a <- Foo 1
  b <- Foo 2
  pure (a + b)

instance Monad Foo where
  Foo a >>= f = f a
