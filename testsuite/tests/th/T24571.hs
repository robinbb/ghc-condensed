{-# LANGUAGE TemplateHaskell, RequiredTypeArguments #-}
module T24571 where

import Data.Proxy (Proxy(Proxy))

g :: forall a -> Proxy a
g $([p| _a |]) = Proxy
