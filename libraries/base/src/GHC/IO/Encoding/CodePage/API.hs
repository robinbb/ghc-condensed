{-# LANGUAGE Safe #-}

module GHC.IO.Encoding.CodePage.API (
    mkCodePageEncoding
  ) where

import GHC.Internal.Classes ((==))
import GHC.Internal.Control.Monad ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)

import GHC.Internal.IO.Encoding.CodePage.API
