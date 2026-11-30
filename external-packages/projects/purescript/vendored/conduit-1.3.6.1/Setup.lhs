#!/usr/bin/env runhaskell

> module Main where
> import Control.Monad (fail)
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (concat, concatMap, filter, length, map, product, repeat,
>                   replicate, reverse, scanl, sum, tail, take, unlines, zip,
>                   (++))
> import Data.Maybe (Maybe(Just, Nothing), maybe)
> import Data.Either (Either(Left, Right), either)
> import Data.Bool (Bool(True))
> import Data.Function (const, flip, id, ($), (.))
> import Data.Functor ((<$>))
> import Control.Monad (Monad(return, (>>), (>>=)), mapM_, sequence_)
> import Control.Applicative (Applicative(liftA2, pure, (*>), (<*>)))
> import Data.Eq (Eq((==)))
> import Data.Ord (Ord(min, (<=)))
> import Data.Enum (Enum(enumFromTo))
> import Data.Int (Int)
> import Data.String (String)
> import Data.Monoid (Monoid(mappend, mconcat))
> import Text.Read (read)
> import Text.Show (Show(show))
> import System.IO (IO, putStr)
> import Prelude (Integer, Integral(div, mod), Num((*), (+), (-)), even, odd,
>                 seq, subtract, undefined, ($!))
> import Distribution.Simple

> main :: IO ()
> main = defaultMain
