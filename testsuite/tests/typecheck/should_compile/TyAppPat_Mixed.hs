{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}

module Main where

import Prelude (fromInteger)

import Data.List (reverse, (++))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (print)
import Prelude (Integer)

data Foo b where
  MkFoo :: forall b a. a -> (b -> a -> String) -> Foo b

foo :: Foo b -> b -> String
foo (MkFoo @b @a x f) u = f (u :: b) (x :: a)

main = do
  print (foo (MkFoo "hello" (\x y -> reverse y ++ show x)) (6 :: Integer))
