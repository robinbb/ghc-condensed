
module Main (main) where

import Control.Monad ((>>))
import Prelude (fromInteger, maybe, error)

import Data.Tuple (fst)
import Data.Function (($), (.))
import Data.Functor ((<$>))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (undefined)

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
