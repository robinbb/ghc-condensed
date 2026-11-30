module T15445 where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)

import T15445a


foo :: IO ()
foo = do { print (plusTwoRec [1..10 :: Int])
         ; print (plusTwoRec' [1..20 :: Int]) }
