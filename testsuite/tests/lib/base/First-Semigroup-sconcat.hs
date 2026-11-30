module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Function (($), (.))
import System.IO (print)
import Prelude (undefined)

import Data.Semigroup (sconcat, First(..))
import Data.List.NonEmpty (NonEmpty(..))

main = do
  print . sconcat $ First 1 :| undefined
  print . sconcat $ First 1 :| First 2 : []
