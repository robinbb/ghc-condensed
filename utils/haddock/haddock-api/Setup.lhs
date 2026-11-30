#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Data.String (fromString)
> import GHC.Records (getField)
> import Prelude (fromInteger, fromRational, negate)
> import Distribution.Simple
> main = defaultMain
