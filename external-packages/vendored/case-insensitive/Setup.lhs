#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (map, (++))
> import Data.Char (Char)
> import Data.Function (($))
> import Data.String (String)
> import System.IO (IO)
> import Distribution.Simple
> main = defaultMain
