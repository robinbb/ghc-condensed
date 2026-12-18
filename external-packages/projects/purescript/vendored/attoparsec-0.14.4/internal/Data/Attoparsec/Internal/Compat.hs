{-# LANGUAGE CPP #-}
{-# LANGUAGE MagicHash #-}
module Data.Attoparsec.Internal.Compat where

import Prelude (fromInteger)

import Data.Int (Int)

import Data.ByteString.Internal (ByteString(..))
import Data.Word (Word8)
import Foreign.ForeignPtr (ForeignPtr)

import Data.ByteString.Internal (plusForeignPtr)

withPS :: ByteString -> (ForeignPtr Word8 -> Int -> Int -> r) -> r
withPS (BS fp len)     kont = kont fp 0   len
{-# INLINE withPS #-}

mkPS :: ForeignPtr Word8 -> Int -> Int -> ByteString
mkPS fp off len = BS (plusForeignPtr fp off) len
{-# INLINE mkPS #-}
