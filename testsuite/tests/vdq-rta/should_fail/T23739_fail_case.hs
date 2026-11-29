{-# LANGUAGE RequiredTypeArguments #-}

module T23739_fail_case where

import Prelude  -- prelude-imports: no dump; list the names by hand

bad :: forall (b :: Bool) -> String
bad t =
  case t of
    False -> "False"
    True  -> "True"
