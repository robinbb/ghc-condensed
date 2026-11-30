-- |
-- Module      :  System.Win32.Encoding
-- Copyright   :  2012 shelarcy
-- License     :  BSD-style
--
-- Maintainer  :  shelarcy@gmail.com
-- Stability   :  Provisional
-- Portability :  Non-portable (Win32 API)
--
-- Encode/Decode multibyte character using Win32 API.
--

module GHC.IO.Windows.Encoding
  ( encodeMultiByte
  , encodeMultiByteIO
  , encodeMultiByteRawIO
  , decodeMultiByte
  , decodeMultiByteIO
  , wideCharToMultiByte
  , multiByteToWideChar
  , withGhcInternalToUTF16
  , withUTF16ToGhcInternal
  ) where

import GHC.Internal.Classes ((==))
import GHC.Internal.Control.Monad ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)

import GHC.Internal.IO.Windows.Encoding
