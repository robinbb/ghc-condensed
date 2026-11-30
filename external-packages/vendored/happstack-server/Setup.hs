#!/usr/bin/env runhaskell
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Control.Monad (Monad(return))
import System.IO (IO, putStrLn)
import Prelude (Num((+)))
import Distribution.Simple
main = defaultMainWithHooks simpleUserHooks
