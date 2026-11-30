module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List ((++))
import Data.Either (Either(Left, Right))
import Data.Bool (Bool(False, True))
import Data.Function (($))
import Control.Monad (Monad(return, (>>=)), mapM_)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Data.String (String)
import Data.Monoid (Monoid(mconcat))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Data.Time

main :: IO ()
main = do
    now <- getCurrentTime
    putStrLn (show (utctDay now) ++ "," ++ show (utctDayTime now))
    putStrLn (show (utcToZonedTime utc now :: ZonedTime))
    myzone <- getCurrentTimeZone
    putStrLn (show (utcToZonedTime myzone now :: ZonedTime))
