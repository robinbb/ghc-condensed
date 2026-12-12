-- The direct implementation of drop and dropWhile operates in O(1) space.
-- This regression test asserts that potential fusion rules for dropWhile/drop
-- maintain that property for the fused pipelines in dropWhile2 and drop2 (which
-- are marked NOINLINE for that purpose).
-- #23021 was opened because we had fusion rules in place that did not maintain
-- this property.

import Control.Monad ((>>))
import Prelude (fromInteger, maybe, error)
import Data.List (drop, dropWhile)
import Data.Function (($), (.))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import System.IO (IO, print)
import qualified Data.List.NonEmpty as NE
dropWhile2 :: Int -> [Int] -> [Int]
dropWhile2 n = dropWhile (< n) . dropWhile (< n)
{-# NOINLINE dropWhile2 #-}

drop2 :: Int -> [Int] -> [Int]
drop2 n = drop n . drop n
{-# NOINLINE drop2 #-}

main :: IO ()
main = do
  let xs = [0..9999999]
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (dropWhile2 0 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (dropWhile2 1 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (dropWhile2 2 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (dropWhile2 3 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (dropWhile2 4 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (dropWhile2 5 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (drop2 0 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (drop2 1 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (drop2 2 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (drop2 3 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (drop2 4 xs))
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty (drop2 5 xs))
