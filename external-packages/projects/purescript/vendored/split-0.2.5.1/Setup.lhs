#!/usr/bin/env runhaskell
> import Control.Monad ((>>=))
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (all, and, any, break, concat, concatMap, drop, dropWhile,
>                   elem, filter, head, init, last, length, lines, map,
>                   notElem, null, repeat, reverse, span, sum, tail, take,
>                   words, zipWith, (++), (!!))
> import Data.Maybe (Maybe(Just, Nothing), maybe)
> import Data.Tuple (uncurry)
> import Data.Bool (Bool(False, True), not, (&&))
> import Data.Char (Char)
> import Data.Function (($), (.))
> import Data.Functor ((<$>))
> import Control.Monad (Monad((>>)), MonadFail(fail), mapM)
> import Data.Eq (Eq((/=), (==)))
> import Data.Ord (Ord(max, (<=), (>=)))
> import Data.Int (Int)
> import Text.Show (Show(show))
> import System.IO (IO)
> import Prelude (Integer, Integral(div, mod), Num((*), (-)))
> import Distribution.Simple
> main = defaultMain
