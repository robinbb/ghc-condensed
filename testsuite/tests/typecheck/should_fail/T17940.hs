{-# LANGUAGE MagicHash #-}
module T17940 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import GHC.Exts

index# :: ByteArray# -> Int# -> Word8#
index# a i = _ (indexWord8Array# a i)
