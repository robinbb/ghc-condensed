#!/usr/bin/runhaskell
> module Main (main) where

> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
