#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import System.IO (IO)
> import Distribution.Simple
> main = defaultMain