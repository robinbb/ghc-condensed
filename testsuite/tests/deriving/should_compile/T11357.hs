{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE TypeFamilies #-}
module T11357 where

import GHC.Generics (Generic1)

data family   ProxyFam (a :: k)
data instance ProxyFam (_ :: _) = ProxyCon deriving Generic1
