#!/usr/bin/env runhaskell

> module Main where
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (filter, (++))
> import Data.Maybe (Maybe(Just, Nothing))
> import Data.Function (($))
> import Data.Functor (Functor(fmap))
> import Data.Eq (Eq((/=), (==)))
> import Data.Enum (Enum(fromEnum))
> import Data.String (String)
> import Text.Show (Show(show))
> import System.IO (IO)
> import Prelude (error, fromIntegral)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
