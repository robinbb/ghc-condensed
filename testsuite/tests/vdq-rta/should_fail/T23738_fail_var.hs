{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TypeAbstractions #-}

module T23738_fail_var where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy(Proxy))

vfun :: forall (a :: k) -> Proxy a -> ()
vfun (type _) _ = ()

f :: Int -> ()
f a = vfun a Proxy