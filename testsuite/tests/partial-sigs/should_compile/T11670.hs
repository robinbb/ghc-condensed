{-# LANGUAGE PartialTypeSignatures #-}

module T11670 where

import Prelude (fromInteger)

import System.IO (IO)
import Prelude (undefined)

import Foreign.C.Types
import Foreign.Storable
import Foreign.Ptr

peek :: Ptr a -> IO CLong
peek _ptr = peekElemOff undefined 0 :: IO _

peek2 :: Ptr a -> IO CLong
peek2 _ptr = peekElemOff undefined 0 :: _ => IO _

-- castPtr :: Ptr a -> Ptr b
-- peekElemOff :: Storable a => Ptr a -> Int -> IO a
