
module Main where

import Control.Monad ((>>))

import Data.Bool (Bool(True))
import Data.Function (($))
import Data.String (String)
import System.IO (print)
import Prelude (undefined)

newtype T = C { f :: String }

{-
hugs (Sept 2006) gives
"bc"
Program error: Prelude.undefined
hugs trac #48
-}

main = do print $ case C "abc" of
                  C { f = v } -> v
          print $ case undefined of
                  C {} -> True

