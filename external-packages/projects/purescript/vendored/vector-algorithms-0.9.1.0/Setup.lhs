#!/usr/bin/env runhaskell
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Data.Function (const, ($), (.))
> import Data.Ord (Ord(compare))
> import Data.Int (Int)
> import Data.Word (Word)
> import Data.String (String)
> import System.IO (putStrLn)
> import Distribution.Simple
> main = defaultMain
