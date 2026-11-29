{-# LANGUAGE RequiredTypeArguments #-}

module T23739_fail_ret where

import Prelude  -- prelude-imports: no dump; list the names by hand

bad :: forall (a :: k) -> k
bad t = t
