-- !!! Check that -funbox-strict-fields doesn't mess up deriving (can't be in an options pragma, it's in the Makefile)
-- !!!  (it did in 4.04)

module Main( main ) where

import Prelude (fromInteger)

import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (putStrLn)

data X = X !Int deriving Eq

main = putStrLn (show (X 2 == X 2))
