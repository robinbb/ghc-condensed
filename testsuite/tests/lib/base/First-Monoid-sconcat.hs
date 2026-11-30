module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($), (.))
import System.IO (print)
import Prelude (undefined)

import Data.Monoid (First(..))
import Data.Semigroup (sconcat)
import Data.List.NonEmpty (NonEmpty(..))

main = do
  print . sconcat $ First Nothing :| First (Just 1) : undefined
  print . sconcat $ First (Just 2) :| undefined
  print . sconcat $ First Nothing :| First Nothing : First (Just 3) : []
