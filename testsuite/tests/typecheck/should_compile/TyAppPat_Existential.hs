{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}

module Main where

import Prelude

data Foo where
  MkFoo :: forall a. a -> (a -> String) -> Foo

foo :: Foo -> String
foo (MkFoo @a x f) = f (x :: a)

main = do
  print (foo (MkFoo "hello" reverse))
