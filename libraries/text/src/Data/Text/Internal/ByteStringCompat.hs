{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE CPP #-}
{-# LANGUAGE MagicHash #-}
module Data.Text.Internal.ByteStringCompat (mkBS, withBS) where

import Data.Int (Int)

import Data.ByteString.Internal (ByteString (..))
import Data.Word (Word8)
import Foreign.ForeignPtr (ForeignPtr)


mkBS :: ForeignPtr Word8 -> Int -> ByteString
mkBS dfp n = BS dfp n
{-# INLINE mkBS #-}

withBS :: ByteString -> (ForeignPtr Word8 -> Int -> r) -> r
withBS (BS !sfp !slen)       kont = kont sfp slen
{-# INLINE withBS #-}
