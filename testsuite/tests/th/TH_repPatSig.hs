
module Main
where

import Data.Maybe (Maybe(Just))
import Data.Either (Either)
import Data.Char (Char)
import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)

import TH_repPatSig_asserts

assertFoo [d| foo :: Int -> Int
              foo (x :: Int) = x
            |]

assertCon [| \(x :: Either Char Int -> (Char, Int)) -> x |]

assertVar [| \(x :: Maybe a) -> case x of Just y -> (y :: a) |]

main :: IO ()
main = return ()

