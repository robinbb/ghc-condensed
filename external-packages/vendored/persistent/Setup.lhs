#!/usr/bin/env runhaskell

> module Main where
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Data.String (fromString)
> import Prelude (fromInteger, fromRational, negate)
> import Data.Function (($))
> import System.IO (IO)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
