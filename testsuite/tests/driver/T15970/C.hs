module Main where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Data.Function (($), (.))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import B

data MyDataType = MyDataType String Int deriving Show

instance TypeClass MyDataType where
    printA = putStrLn . show

main :: IO ()
main = do
    let myValue = MyDataType "haha" 99
    sz <- getSize myValue
    putStrLn $ show sz
    printA myValue
