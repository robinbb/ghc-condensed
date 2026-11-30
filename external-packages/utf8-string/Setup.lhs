#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (concat, filter, map, replicate, (++))
> import Data.Bool ((||))
> import Data.Char (Char)
> import Data.Function (($))
> import Data.Eq (Eq((/=)))
> import Data.Ord (Ord((>)))
> import System.IO (IO)
> import Distribution.Simple
> main = defaultMain
