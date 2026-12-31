
module Main (main) where

import Prelude

import Data.List (unsnoc)
import qualified Data.List.NonEmpty as NE

main :: IO ()
main = do
  print $ unsnoc ([] :: [Int])
  print $ unsnoc [1]
  print $ unsnoc [1, 2, 3]
  print $ fst <$> unsnoc [undefined :: Int]
  print $ (maybe (error "head: empty list") NE.head . NE.nonEmpty) . fst <$> unsnoc (1 : 2 : undefined)
  print $ (maybe (error "head: empty list") NE.head . NE.nonEmpty) . fst <$> unsnoc [1..]
