module Main (main) where

import Prelude

import Data.Time

main :: IO ()
main = do
    now <- getZonedTime
    putStrLn $ show now
