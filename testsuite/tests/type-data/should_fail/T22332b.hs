{-# LANGUAGE TypeData #-}
module T22332b where

import Prelude

type data X1 = T
data X2 = T
data Proxy a

f :: Proxy T
f = f :: Proxy 'T
