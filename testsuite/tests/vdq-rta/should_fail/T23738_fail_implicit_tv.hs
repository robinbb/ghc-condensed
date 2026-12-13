{-# LANGUAGE RequiredTypeArguments #-}

module T23738_fail_implicit_tv where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy(Proxy))

vfun :: forall (a :: k) -> Proxy a -> ()
vfun (type _) _ = ()

rNothing = vfun (Nothing :: Maybe a) Proxy
rLeft = vfun (Left :: a -> Either a b) Proxy