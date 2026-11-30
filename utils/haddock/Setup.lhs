#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import GHC.Records (getField)
> import Prelude (fromInteger, fromRational, negate)
> import Control.Monad (Monad((>>=)))
> import System.IO (IO)
> import Distribution.Simple
> main = defaultMain
