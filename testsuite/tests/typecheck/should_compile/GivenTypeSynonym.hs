{-# LANGUAGE TypeFamilies #-}
module Main where

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)
import Prelude (type (~))

data A a

type T a = A a


f :: (A a ~ T Int) => a -> Int
f x = x


main :: IO ()
main = return ()
