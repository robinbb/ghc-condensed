module Main where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import GHC.Records (getField)
import Prelude (fromInteger, fromRational, negate)

import Distribution.Simple

main :: IO ()
main = defaultMain
