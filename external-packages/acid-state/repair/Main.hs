module Main where


import Control.Monad ((>>=), (>>))

import System.IO (IO)

import Data.Acid.Repair
import System.Directory

main :: IO ()
main = do
    directory <- getCurrentDirectory
    repairEvents directory
    repairCheckpoints directory
