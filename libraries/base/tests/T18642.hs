module Main where

import Prelude

import Data.List (transpose)
import GHC.Stats
import System.Exit
import qualified Data.List.NonEmpty as NE

thingy :: [[[Int]]]
thingy = [ [[1],[2]], [[1..10^7], [3]]]

thingy2 :: [[[Int]]]
thingy2 = [ [[1],[2]], [[3], [2..10^7+1]]]

main = do
  htr : _ <- pure $ transpose thingy
  print $ even $ foldl' (+) 0 . (maybe (error "head: empty list") NE.head . NE.nonEmpty) . (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) $ htr

  _ : ttr2 <- pure $ transpose thingy2
  print $ even $ foldl' (+) 0 . (maybe (error "head: empty list") NE.head . NE.nonEmpty) . (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) . (maybe (error "head: empty list") NE.head . NE.nonEmpty) $ ttr2

  maxLiveBytes <- max_live_bytes <$> getRTSStats
  if (maxLiveBytes) < 200_000
  then putStrLn "Test is running in the expected residency limit"
  else do
    putStrLn $ "Test is running with " <> show maxLiveBytes <> " bytes of residency!"
    exitFailure

