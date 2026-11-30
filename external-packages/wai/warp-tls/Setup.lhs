#!/usr/bin/env runhaskell

> module Main where
> import Control.Monad ((>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (length)
> import Data.Maybe (Maybe(Just, Nothing), maybe)
> import Data.Bool (Bool(False, True))
> import Data.Function (($), (.))
> import Data.Functor (Functor(fmap))
> import Control.Monad (MonadFail(fail))
> import Control.Applicative (Applicative(pure))
> import Data.Eq (Eq((==)))
> import Text.Show (Show(show))
> import System.IO (IO)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
