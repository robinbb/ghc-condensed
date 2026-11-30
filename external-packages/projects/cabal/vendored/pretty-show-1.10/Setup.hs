module Main (main) where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Distribution.Simple (defaultMain)

main :: IO ()
main = defaultMain
