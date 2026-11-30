module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Distribution.Simple

main :: IO ()
main = defaultMainWithHooks autoconfUserHooks
