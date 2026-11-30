{-# LANGUAGE OverloadedStrings #-}

module Network.HTTP.Date.Formatter (formatHTTPDate) where

import Control.Monad ((>>))
import Data.String (fromString)
import Prelude (fromInteger)

import Data.Bool (otherwise, (||))
import Data.Function (($))
import Control.Monad (mapM_)
import Data.Ord (Ord((<), (>)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Integral(quot, quotRem, rem), Num((*), (+)), fromIntegral)

import Data.ByteString.Char8 ()
import Data.ByteString.Internal
import Data.Word
import Foreign.ForeignPtr
import Foreign.Marshal.Utils (copyBytes)
import Foreign.Ptr
import Foreign.Storable
import Network.HTTP.Date.Types

----------------------------------------------------------------

-- | Generating HTTP Date in RFC1123 style.
--
-- >>> formatHTTPDate defaultHTTPDate {hdYear = 1994, hdMonth = 11, hdDay = 15, hdHour = 8, hdMinute = 12, hdSecond = 31, hdWkday = 2}
-- "Tue, 15 Nov 1994 08:12:31 GMT"
--
-- Out-of-range fields are rendered as underscores.
--
-- >>> formatHTTPDate defaultHTTPDate {hdYear = 10000, hdMonth = 13, hdDay = 32, hdHour = 24, hdMinute = -1, hdSecond = 61, hdWkday = 0}
-- "___, __ ___ ____ __:__:__ GMT"
formatHTTPDate :: HTTPDate -> ByteString
formatHTTPDate hd =
    unsafeCreate 29 $ \ptr -> do
        cpy3 ptr weekDays (3 * w)
        poke (ptr `plusPtr` 3) comma
        poke (ptr `plusPtr` 4) spc
        int2 (ptr `plusPtr` 5) 1 31 d
        poke (ptr `plusPtr` 7) spc
        cpy3 (ptr `plusPtr` 8) months (3 * m)
        poke (ptr `plusPtr` 11) spc
        int4 (ptr `plusPtr` 12) y
        poke (ptr `plusPtr` 16) spc
        int2 (ptr `plusPtr` 17) 0 23 h
        poke (ptr `plusPtr` 19) colon
        int2 (ptr `plusPtr` 20) 0 59 n
        poke (ptr `plusPtr` 22) colon
        int2 (ptr `plusPtr` 23) 0 60 s
        poke (ptr `plusPtr` 25) spc
        poke (ptr `plusPtr` 26) (71 :: Word8)
        poke (ptr `plusPtr` 27) (77 :: Word8)
        poke (ptr `plusPtr` 28) (84 :: Word8)
  where
    y = hdYear hd
    -- Out-of-range values are rendered as "___" to avoid reading
    -- outside the tables.
    m = let m0 = hdMonth hd in if m0 < 1 || m0 > 12 then 0 else m0
    d = hdDay hd
    h = hdHour hd
    n = hdMinute hd
    s = hdSecond hd
    w = let w0 = hdWkday hd in if w0 < 1 || w0 > 7 then 0 else w0
    cpy3 :: Ptr Word8 -> ForeignPtr Word8 -> Int -> IO ()
    cpy3 ptr p o = withForeignPtr p $ \fp ->
        copyBytes ptr (fp `plusPtr` o) 3

----------------------------------------------------------------

int2 :: Ptr Word8 -> Int -> Int -> Int -> IO ()
int2 ptr lo hi n
    | n < lo || n > hi = do
        poke ptr underscore
        poke (ptr `plusPtr` 1) underscore
    | otherwise = do
        poke ptr (i2w8 (n `quot` 10))
        poke (ptr `plusPtr` 1) (i2w8 (n `rem` 10))

int4 :: Ptr Word8 -> Int -> IO ()
int4 ptr n0
    | n0 < 0 || n0 > 9999 = mapM_ (\i -> poke (ptr `plusPtr` i) underscore) [0 .. 3]
    | otherwise = do
        let (n1, x1) = n0 `quotRem` 10
            (n2, x2) = n1 `quotRem` 10
            (x4, x3) = n2 `quotRem` 10
        poke ptr (i2w8 x4)
        poke (ptr `plusPtr` 1) (i2w8 x3)
        poke (ptr `plusPtr` 2) (i2w8 x2)
        poke (ptr `plusPtr` 3) (i2w8 x1)

i2w8 :: Int -> Word8
i2w8 n = fromIntegral n + zero

----------------------------------------------------------------

months :: ForeignPtr Word8
months = let (BS p _) = "___JanFebMarAprMayJunJulAugSepOctNovDec" in p

weekDays :: ForeignPtr Word8
weekDays = let (BS p _) = "___MonTueWedThuFriSatSun" in p

----------------------------------------------------------------

spc :: Word8
spc = 32

comma :: Word8
comma = 44

colon :: Word8
colon = 58

zero :: Word8
zero = 48

underscore :: Word8
underscore = 95
