#!/usr/bin/env runhaskell
> import Control.Monad (fail, (>>=))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (filter, length, replicate, sum, words, (++))
> import Data.Maybe (Maybe(Just, Nothing))
> import Data.Either (Either(Left, Right))
> import Data.Function (($), (.))
> import Data.Functor (Functor(fmap))
> import Control.Monad (Monad(return, (>>)))
> import Data.Eq (Eq((==)))
> import Data.Bounded (Bounded(minBound))
> import Data.Int (Int)
> import Data.String (String)
> import Text.Show (Show(show))
> import System.IO (IO, putStrLn)
> import Prelude (Fractional((/)), Num((*), (-)))
> import Distribution.Simple
> main = defaultMain
