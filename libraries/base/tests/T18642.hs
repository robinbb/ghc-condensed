module Main where

import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, maybe, error)

import Data.Function (($), (.))
import Data.Functor ((<$>))
import Control.Applicative (Applicative(pure))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show(show))
import System.IO (print, putStrLn)
import Prelude (Num((+)), even, (^))

import Data.List (transpose, foldl')
import GHC.Stats
import System.Exit
import qualified Data.List.NonEmpty as NE

thingy :: [[[Int]]]
thingy = [ [[1],[2]], [[1..10^7], [3]]]

thingy2 :: [[[Int]]]
thingy2 = [ [[1],[2]], [[3], [2..10^7+1]]]

main = do
  htr : ttr <- pure $ transpose thingy
  print $ even $ foldl' (+) 0 . (maybe (error "head: empty list") NE.head . NE.nonEmpty) . (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) $ htr

  htr2 : ttr2 <- pure $ transpose thingy2
  print $ even $ foldl' (+) 0 . (maybe (error "head: empty list") NE.head . NE.nonEmpty) . (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) . (maybe (error "head: empty list") NE.head . NE.nonEmpty) $ ttr2

  maxLiveBytes <- max_live_bytes <$> getRTSStats
  if (maxLiveBytes) < 200_000
  then putStrLn "Test is running in the expected residency limit"
  else do
    putStrLn $ "Test is running with " <> show maxLiveBytes <> " bytes of residency!"
    exitFailure

