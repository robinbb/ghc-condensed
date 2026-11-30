module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (putStrLn)

import SafeLang09_A -- trusted lib
import SafeLang09_B -- untrusted plugin

main = do
    let r = res [(1::Int)]
    putStrLn $ "Result: " ++ show r 
    putStrLn $ "Result: " ++ show function

