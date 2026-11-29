-- Crashed older GHCs when loaded into GHCi

module Main where

import Data.Enum (Enum)
import Text.Show (Show)
import System.IO (print)

data T a = A | B | C deriving( Enum, Show )

main = print [A ..]
