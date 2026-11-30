{-# LANGUAGE MagicHash, UnboxedTuples #-}

module T502 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Tuple (snd)
import Data.Int (Int)
import Prelude (undefined)

-- As per #502, the following type error message should correctly
-- display the unboxed tuple type.
bar :: Int
bar = snd foo
  where foo :: (# Int, Int #)
        foo = undefined
