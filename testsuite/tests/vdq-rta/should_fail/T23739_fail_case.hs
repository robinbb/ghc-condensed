{-# LANGUAGE RequiredTypeArguments #-}

module T23739_fail_case where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy)

bad :: forall (b :: Bool) -> Proxy b -> String
bad t _ =
  case t of
    False -> "False"
    True  -> "True"
