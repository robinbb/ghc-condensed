{-# LANGUAGE RequiredTypeArguments #-}

module T23739_fail_ret where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy)

bad :: forall (a :: k) -> Proxy a
bad t = t
