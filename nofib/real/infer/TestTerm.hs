module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.List (concat, lines, map, (++))
import Data.Function (($))
import Data.String (String)
import Text.Read (read, reads)
import Text.Show (Show(show))
import System.IO (getContents, print)

import Parse
import Term
main          =  interact (linesP (reads :: (Parse String Term)))
