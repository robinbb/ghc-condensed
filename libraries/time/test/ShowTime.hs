module Main (main) where

import Control.Monad ((>>=))

import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Data.Time

main :: IO ()
main = do
    now <- getZonedTime
    putStrLn $ show now
