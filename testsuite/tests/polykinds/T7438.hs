{-# LANGUAGE GADTs #-}

module T7438 where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import T7438a

go Nil acc = acc
