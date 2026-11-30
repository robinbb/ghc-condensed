#!/usr/bin/runhaskell
> module Main (main) where

> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.Function (($))
> import Data.Functor (Functor(fmap))
> import Data.Eq (Eq)
> import Data.Int (Int)
> import Text.Show (Show)
> import System.IO (IO)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
