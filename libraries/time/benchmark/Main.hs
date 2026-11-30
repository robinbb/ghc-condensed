module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($), (.))
import Control.Monad (Monad((>>=)))
import System.IO (IO, print)

import Criterion.Main
import Data.Time
import Data.Time.Clock.POSIX
import Data.Time.Clock.System

main :: IO ()
main = do
    getCurrentTime >>= print
    getPOSIXTime >>= print . posixSecondsToUTCTime
    getZonedTime >>= print
    ct <- getCurrentTime
    defaultMain
        [ bench "getCurrentTime" $ nfIO getCurrentTime
        , bench "getPOSIXTime" $ nfIO getPOSIXTime
        , bench "getSystemTime" $ nfIO getSystemTime
        , bench "getTimeZone" $ nfIO $ getTimeZone ct
        , bench "getCurrentTimeZone" $ nfIO getCurrentTimeZone
        , bench "getZonedTime" $ nfIO getZonedTime
        ]
