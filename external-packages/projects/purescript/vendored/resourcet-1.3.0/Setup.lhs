#!/usr/bin/env runhaskell

> module Main where
> import Control.Monad (fail, (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List ((++))
> import Data.Maybe (Maybe(Just, Nothing))
> import Data.Either (Either(Left, Right))
> import Data.Bool (Bool(False, True))
> import Data.Function (const, ($), (.))
> import Control.Monad (Monad(return, (>>=)))
> import Data.Eq (Eq((==)))
> import Data.Int (Int)
> import Text.Show (Show(show))
> import System.IO (IO)
> import Prelude (error, undefined)
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
