{-# LANGUAGE MagicHash, ExtendedLiterals, RequiredTypeArguments #-}

module T25258 where

import GHC.Exts
import Data.Proxy (Proxy(Proxy))
import GHC.Word

f :: Int# -> forall t -> Proxy t
f _ _ = Proxy

x4 :: forall t -> Proxy t
x4 = f 0x08#Int

x5 :: Proxy Int
x5 = f 0x08# Int

x6 :: Word8
x6 = W8# (-10#Word8) -- we now allow negative unsigned extended literals (with a warning)
