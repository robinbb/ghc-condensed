module Main where

import Prelude

import Data.Time

main :: IO ()
main = do
    zone <- getCurrentTimeZone
    putStrLn (timeZoneOffsetString zone)
