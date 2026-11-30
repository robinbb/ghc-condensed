{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}

module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Bool (Bool(True))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (print)
import Prelude (Integer)

data Foo a b where
  MkFoo :: forall b a. a -> (a -> b -> String) -> Foo a b

foo :: Foo a b -> b -> String
foo (MkFoo @c @d x f) t = f (x :: d) (t :: c)

main = do
  print (foo (MkFoo True (\x y -> show x ++ show y) :: Foo Bool Integer) (6 :: Integer))
