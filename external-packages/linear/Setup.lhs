#!/usr/bin/runhaskell
> module Main (main) where

> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.Function (($))
> import System.IO (IO, putStrLn)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
