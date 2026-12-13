{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_lam_arg where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy(Proxy))

f :: forall (a :: k) -> Proxy a
f (type _) = Proxy

x = f (\_ -> _)