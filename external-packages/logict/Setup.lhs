#!/usr/bin/env runhaskell

> import Control.Monad (fail)
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (all, concatMap, foldr, lines, map, null, take)
> import Data.Maybe (Maybe(Just, Nothing), maybe)
> import Data.Either (Either(Left, Right))
> import Data.Tuple (fst)
> import Data.Bool (Bool(True), (&&))
> import Data.Char (Char)
> import Data.Function (const, flip, ($), (.))
> import Data.Functor ((<$>))
> import Control.Monad (Monad(return, (>>), (>>=)), (=<<))
> import Control.Applicative (Applicative(pure))
> import Data.Eq (Eq((/=), (==)))
> import Data.Ord (Ord((<=), (>)))
> import Data.Int (Int)
> import Data.String (String)
> import Data.Monoid (Monoid(mappend, mempty))
> import Text.Show (Show(show))
> import System.IO (IO)
> import Prelude (Integer, Integral(mod), Num((+), (-)), even, odd)
> import Distribution.Simple
> main = defaultMain
