module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List ((++))
import Control.Monad (mapM_)
import Data.String (String)
import System.IO (IO, putStrLn)

import Data.Time

showTZ :: TimeZone -> String
showTZ tz =
    (formatTime defaultTimeLocale "%Z %z" tz)
        ++ ( if timeZoneSummerOnly tz
                then " DST"
                else ""
           )

main :: IO ()
main = mapM_ (\tz -> putStrLn (showTZ tz)) (knownTimeZones defaultTimeLocale)
