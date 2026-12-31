module Main where

import Prelude

data A a

type T a = A a


f :: (A a ~ T Int) => a -> Int
f x = x


main :: IO ()
main = return ()
