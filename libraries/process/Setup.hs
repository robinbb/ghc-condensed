module Main (main) where

-- Cabal
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Distribution.Simple
  ( defaultMainWithHooks
  , autoconfUserHooks
  )

--------------------------------------------------------------------------------

main :: IO ()
main = defaultMainWithHooks autoconfUserHooks
