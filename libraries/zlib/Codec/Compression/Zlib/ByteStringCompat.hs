-- Lifted from the text package, with light editing:
-- Data.Text.Internal.ByteStringCompat

{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE CPP #-}
{-# LANGUAGE MagicHash #-}
module Codec.Compression.Zlib.ByteStringCompat (mkBS, withBS) where

import Data.Int (Int)

import Data.ByteString.Internal (ByteString (..))
import Data.Word (Word8)
import Foreign.ForeignPtr (ForeignPtr)

import GHC.ForeignPtr (plusForeignPtr)

mkBS :: ForeignPtr Word8 -> Int -> Int -> ByteString
mkBS dfp o n = BS (plusForeignPtr dfp o) n
{-# INLINE mkBS #-}

withBS :: ByteString -> (ForeignPtr Word8 -> Int -> r) -> r
withBS (BS !sfp !slen)       kont = kont sfp slen
{-# INLINE withBS #-}

