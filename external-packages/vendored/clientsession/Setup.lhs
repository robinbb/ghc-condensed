#!/usr/bin/env runhaskell

> module Main where
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (replicate, (++))
> import Data.Maybe (Maybe(Just), maybe)
> import Data.Either (Either(Right), either)
> import Data.Bool (Bool, not)
> import Data.Function (($), (.))
> import Data.Functor (Functor(fmap))
> import Control.Monad (Monad(return), (=<<))
> import Data.Eq (Eq((/=), (==)))
> import Text.Show (Show(show))
> import System.IO (IO)
> import Prelude (Num((+)), error)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
