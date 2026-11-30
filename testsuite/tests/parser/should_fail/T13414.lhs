#!/usr/bin/env runhaskell
> module T13414 where
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> main = invalid_ident_
