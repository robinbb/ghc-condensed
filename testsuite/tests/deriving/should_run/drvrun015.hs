-- The leading underscore killed GHC 5.04

module Main where

import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (print)

data Obj = Obj {_id, p1, p2::Int} deriving (Show, Read)


main = print (show (read "Obj {_id=1,p1=10,p2=20}" :: Obj))
