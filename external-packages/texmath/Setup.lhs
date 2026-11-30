#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (break, lookup, map)
> import Data.Maybe (Maybe(Just, Nothing), maybe)
> import Data.Either (Either(Left, Right))
> import Data.Bool (Bool(False, True))
> import Data.Function (($), (.))
> import Data.Functor (Functor(fmap), (<$>))
> import Control.Monad (Monad(return))
> import Data.Eq (Eq)
> import Data.Ord (Ord)
> import Data.Semigroup (Semigroup((<>)))
> import Text.Read (read, reads)
> import System.IO (IO, readFile)
> import Prelude (error)
> import Distribution.Simple
> main = defaultMain
